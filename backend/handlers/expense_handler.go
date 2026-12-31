package handlers

import (
	"errors"
	"net/http"
	"splitwise-go/database"
	"splitwise-go/models"
	"splitwise-go/services"
	"splitwise-go/websocket"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func CreateExpense(c *gin.Context) {
	userIdVal, exists := c.Get("userId")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}
	userId := userIdVal.(string)

	var input models.Expense
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// In Splitwise, user_id on the Expense represents the PAYER.
	// The payer defaults to the caller; someone else may be the payer only inside a
	// group where both are members (checked in authorizeExpense).
	clientID := clientRecordID(input.ID) // read before sanitizeExpenseInput clears it
	sanitizeExpenseInput(&input)
	if input.UserID == "" {
		input.UserID = userId
	}

	// Validates amounts/splits. PERSONAL and INCOME expenses never keep splits, which
	// prevents the dashboard counting them twice.
	if herr := validateExpenseShape(&input); herr != nil {
		respondError(c, herr)
		return
	}
	if herr := authorizeExpense(database.DB, userId, &input); herr != nil {
		respondError(c, herr)
		return
	}

	keepOwnBudgetChoice(userId, input.Splits, nil)

	// The device may be sending this expense again because it never saw the answer.
	if clientID != "" {
		repeated, herr := findRepeatedExpense(database.DB, userId, clientID)
		if herr != nil {
			respondError(c, herr)
			return
		}
		if repeated != nil {
			c.JSON(http.StatusOK, repeated)
			return
		}
		input.ID = clientID
	}

	// Default date if not provided
	if input.ExpenseDate.IsZero() {
		input.ExpenseDate = time.Now()
	}

	// Use Transaction for atomicity
	err := database.DB.Transaction(func(tx *gorm.DB) error {
		// Create expense and its splits (GORM handles nested creation)
		if err := tx.Create(&input).Error; err != nil {
			return err
		}
		return nil
	})

	if err != nil {
		// Two copies of the same upload can arrive together; the second one fails on the ID.
		if clientID != "" {
			if repeated, herr := findRepeatedExpense(database.DB, userId, clientID); herr == nil && repeated != nil {
				c.JSON(http.StatusOK, repeated)
				return
			}
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to create expense: " + err.Error()})
		return
	}

	// Reload the expense with associations to return full object
	var createdExpense models.Expense
	if err := database.DB.
		Preload("Splits.User").
		Preload("Category"). // Future-ready: Category support
		Preload("Group").
		First(&createdExpense, "id = ?", input.ID).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to load created expense: " + err.Error()})
		return
	}

	// Broadcast to relevant users
	userIDs := make(map[string]bool)
	userIDs[createdExpense.UserID] = true
	userIDs[userId] = true
	for _, s := range createdExpense.Splits {
		userIDs[s.UserID] = true
	}
	if createdExpense.GroupID != nil {
		var gMembers []string
		database.DB.Model(&models.GroupMember{}).Where("group_id = ?", *createdExpense.GroupID).Pluck("user_id", &gMembers)
		for _, mid := range gMembers {
			userIDs[mid] = true
		}
	}

	// Include accepted friends of the creator so both sides always get the update
	var friendRows []struct {
		UserID string
	}
	database.DB.Raw(`
    	SELECT u.id as user_id FROM friendships f
    	JOIN users u ON u.id = f.friend_id
    	WHERE f.user_id = ? AND f.status = 'ACCEPTED'
    	UNION
    	SELECT u.id as user_id FROM friendships f
    	JOIN users u ON u.id = f.user_id
    	WHERE f.friend_id = ? AND f.status = 'ACCEPTED'
	`, createdExpense.UserID, createdExpense.UserID).Scan(&friendRows)

	for _, f := range friendRows {
		userIDs[f.UserID] = true
	}

	var targets []string
	for id := range userIDs {
		targets = append(targets, id)
	}
	websocket.AppHub.BroadcastToUsers(targets, []byte(`{"event":"REFETCH_EXPENSES"}`))

	go notifySplitParticipants(createdExpense, userId)

	c.JSON(http.StatusCreated, createdExpense)
}

func SettleExpense(c *gin.Context) {
	splitId := c.Param("splitId")
	userIdVal, exists := c.Get("userId")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}
	userId := userIdVal.(string)
	if splitId == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "splitId is required"})
		return
	}

	var expenseSplit models.ExpenseSplit
	if err := database.DB.Where("id = ?", splitId).First(&expenseSplit).Error; err != nil {
		if errors.Is(err, gorm.ErrRecordNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": "Split not found"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to settle expense"})
		return
	}

	var exp models.Expense
	if err := database.DB.Where("id = ?", expenseSplit.ExpenseID).First(&exp).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to find expense"})
		return
	}

	// The person who owes the share can mark it paid, and so can whoever paid the
	// expense (confirming they got the money back). Nobody else.
	if userId != expenseSplit.UserID && userId != exp.UserID {
		c.JSON(http.StatusNotFound, gin.H{"error": "Split not found (only the person who owes it or the payer can settle a share)"})
		return
	}
	if exp.IsSettlement {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Settlement payments cannot be settled again"})
		return
	}

	if err := database.DB.Model(&expenseSplit).Update("is_paid", true).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update split"})
		return
	}

	// Collect creator + settler + both their friends
	userIDs := make(map[string]bool)
	userIDs[userId] = true
	userIDs[exp.UserID] = true

	var friendRows []struct{ UserID string }
	database.DB.Raw(`
		SELECT u.id as user_id FROM friendships f
		JOIN users u ON u.id = f.friend_id
		WHERE f.user_id IN (?, ?) AND f.status = 'ACCEPTED'
		UNION
		SELECT u.id as user_id FROM friendships f
		JOIN users u ON u.id = f.user_id
		WHERE f.friend_id IN (?, ?) AND f.status = 'ACCEPTED'
	`, exp.UserID, userId, exp.UserID, userId).Scan(&friendRows)

	for _, f := range friendRows {
		userIDs[f.UserID] = true
	}

	var targets []string
	for id := range userIDs {
		targets = append(targets, id)
	}
	websocket.AppHub.BroadcastToUsers(targets, []byte(`{"event":"REFETCH_EXPENSES"}`))

	// Tell the other party. If the debtor settled, notify the payer; if the payer
	// confirmed, notify the debtor.
	other := exp.UserID
	if userId == exp.UserID {
		other = expenseSplit.UserID
	}
	var settler models.User
	if err := database.DB.Where("id = ?", userId).First(&settler).Error; err == nil && other != userId {
		body := settler.Name + " settled their share of " + exp.Description
		if userId == exp.UserID {
			body = settler.Name + " marked your share of " + exp.Description + " as settled"
		}
		go services.NotifyUser(other, services.PushPayload{
			Title: "Share settled",
			Body:  body,
			URL:   "/split/expense/" + exp.ID,
			Tag:   "settled-" + expenseSplit.ID,
			Type:  "settlement",
		})
	}

	c.JSON(http.StatusOK, gin.H{"message": "Expense settled successfully", "split": expenseSplit})
}

func GetUserExpenses(c *gin.Context) {
	userIdVal, exists := c.Get("userId")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}
	userId := userIdVal.(string)

	changes, herr := readSince(c)
	if herr != nil {
		respondError(c, herr)
		return
	}

	query := database.DB.
		Omit("User").
		Omit("Splits.expenseId").
		Omit("Splits.expense").
		Omit("Splits.User.createdAt").
		Omit("Splits.User.updatedAt").
		Preload("Splits.User").
		Preload("Splits").
		Joins("LEFT JOIN expense_splits ON expense_splits.expense_id = expenses.id").
		Where("expenses.user_id = ? OR expense_splits.user_id = ?", userId, userId)

	ids := []string{}
	if changes.asked {
		if err := database.DB.Model(&models.Expense{}).
			Joins("LEFT JOIN expense_splits ON expense_splits.expense_id = expenses.id").
			Where("expenses.user_id = ? OR expense_splits.user_id = ?", userId, userId).
			Distinct().Pluck("expenses.id", &ids).Error; err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		if !changes.from.IsZero() {
			// Settling a share changes only the split row, so look there as well.
			query = query.Where(
				"expenses.updated_at > ? OR expenses.id IN (SELECT expense_id FROM expense_splits WHERE updated_at > ?)",
				changes.from, changes.from)
		}
	}

	// A month is a different question: it does not apply to "what changed".
	if monthStr := strings.TrimSpace(c.Query("month")); monthStr != "" && !changes.asked {
		if t, err := time.Parse("2006-01", monthStr); err == nil {
			monthStart := time.Date(t.Year(), t.Month(), 1, 0, 0, 0, 0, time.UTC)
			monthEnd := time.Date(t.Year(), t.Month()+1, 1, 0, 0, 0, 0, time.UTC)
			query = query.Where("expenses.expense_date >= ? AND expenses.expense_date < ?", monthStart, monthEnd)
		}
	}

	expenses := []models.Expense{}
	result := query.
		Group("expenses.id"). // Deduplicate because of join
		Order("expenses.expense_date desc").
		Find(&expenses)

	if result.Error != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": result.Error.Error()})
		return
	}

	if changes.asked {
		c.JSON(http.StatusOK, gin.H{"cursor": changes.cursor, "ids": ids, "expenses": expenses})
		return
	}
	c.JSON(http.StatusOK, expenses)
}

func DeleteExpense(c *gin.Context) {
	expenseId := c.Param("expenseId")
	if expenseId == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "expenseId is required"})
		return
	}

	currentUserIdVal, exists := c.Get("userId")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}
	currentUserId := currentUserIdVal.(string)

	// Load before deleting so we can notify relevant users
	var expense models.Expense
	if err := database.DB.Preload("Splits").Where("id = ?", expenseId).First(&expense).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Expense not found"})
		return
	}

	allowed, err := canModifyExpense(database.DB, currentUserId, &expense)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	if !allowed {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to delete this expense"})
		return
	}

	if err := database.DB.Where("id = ?", expenseId).Delete(&models.Expense{}).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to delete expense: " + err.Error()})
		return
	}

	// Notify creator + split users + group members + friends
	userIDs := make(map[string]bool)
	userIDs[expense.UserID] = true
	userIDs[currentUserId] = true
	for _, s := range expense.Splits {
		userIDs[s.UserID] = true
	}
	if expense.GroupID != nil {
		var gMembers []string
		database.DB.Model(&models.GroupMember{}).Where("group_id = ?", *expense.GroupID).Pluck("user_id", &gMembers)
		for _, mid := range gMembers {
			userIDs[mid] = true
		}
	}

	var friendRows []struct{ UserID string }
	database.DB.Raw(`
		SELECT u.id as user_id FROM friendships f
		JOIN users u ON u.id = f.friend_id
		WHERE f.user_id = ? AND f.status = 'ACCEPTED'
		UNION
		SELECT u.id as user_id FROM friendships f
		JOIN users u ON u.id = f.user_id
		WHERE f.friend_id = ? AND f.status = 'ACCEPTED'
	`, expense.UserID, expense.UserID).Scan(&friendRows)

	for _, f := range friendRows {
		userIDs[f.UserID] = true
	}

	var targets []string
	for id := range userIDs {
		targets = append(targets, id)
	}
	websocket.AppHub.BroadcastToUsers(targets, []byte(`{"event":"REFETCH_EXPENSES"}`))

	c.JSON(http.StatusOK, gin.H{"message": "Expense deleted successfully"})
}

// SetExpenseCategory changes only the category. UpdateExpense replaces the whole record,
// splits included, so it cannot be used to fill in a category.
func SetExpenseCategory(c *gin.Context) {
	currentUserId := c.GetString("userId")
	if currentUserId == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	var input struct {
		CategoryID string `json:"categoryId"`
	}
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	if strings.TrimSpace(input.CategoryID) == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "categoryId is required"})
		return
	}

	var expense models.Expense
	if err := database.DB.Preload("Splits").First(&expense, "id = ?", c.Param("expenseId")).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Expense not found"})
		return
	}

	allowed, err := canModifyExpense(database.DB, currentUserId, &expense)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	if !allowed {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to update this expense"})
		return
	}

	var known int64
	if err := database.DB.Model(&models.Category{}).Where("id = ?", input.CategoryID).Count(&known).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	if known == 0 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "unknown categoryId"})
		return
	}

	// Update also moves updatedAt, so other devices pick the change up.
	if err := database.DB.Model(&models.Expense{}).Where("id = ?", expense.ID).
		Update("category_id", input.CategoryID).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update category: " + err.Error()})
		return
	}

	targets := []string{currentUserId, expense.UserID}
	for _, s := range expense.Splits {
		targets = append(targets, s.UserID)
	}
	if expense.GroupID != nil {
		var members []string
		database.DB.Model(&models.GroupMember{}).Where("group_id = ?", *expense.GroupID).Pluck("user_id", &members)
		targets = append(targets, members...)
	}
	websocket.AppHub.BroadcastToUsers(targets, []byte(`{"event":"REFETCH_EXPENSES"}`))

	c.JSON(http.StatusOK, gin.H{"id": expense.ID, "categoryId": input.CategoryID})
}

// SetShareInBudget changes whether the caller's own share of a split counts in their budget.
// It is a private choice: nobody else's numbers change, so nobody else is told.
func SetShareInBudget(c *gin.Context) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}

	var input struct {
		IncludeInBudget *bool `json:"includeInBudget"`
	}
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	if input.IncludeInBudget == nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "includeInBudget is required"})
		return
	}

	// Only the share is touched, so updatedAt of the expense stays and nobody else sees an edit.
	// The share's own updatedAt moves, so the caller's other devices pick the change up.
	result := database.DB.Model(&models.ExpenseSplit{}).
		Where("expense_id = ? AND user_id = ?", c.Param("expenseId"), userID).
		Where("expense_id IN (SELECT id FROM expenses WHERE is_settlement = false AND deleted_at IS NULL)").
		Update("include_in_budget", *input.IncludeInBudget)
	if result.Error != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update share: " + result.Error.Error()})
		return
	}
	if result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, gin.H{"error": "You have no share in this expense"})
		return
	}

	websocket.AppHub.BroadcastToUsers([]string{userID}, []byte(`{"event":"REFETCH_EXPENSES"}`))
	c.JSON(http.StatusOK, gin.H{"id": c.Param("expenseId"), "includeInBudget": *input.IncludeInBudget})
}

func UpdateExpense(c *gin.Context) {
	expenseId := c.Param("expenseId")
	if expenseId == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "expenseId is required"})
		return
	}

	currentUserIdVal, exists := c.Get("userId")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}
	currentUserId := currentUserIdVal.(string)

	var input models.Expense
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	var existingExpense models.Expense
	if err := database.DB.Preload("Splits").First(&existingExpense, "id = ?", expenseId).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Expense not found"})
		return
	}

	allowed, permErr := canModifyExpense(database.DB, currentUserId, &existingExpense)
	if permErr != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": permErr.Error()})
		return
	}
	if !allowed {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to update this expense"})
		return
	}

	// Validate the NEW state the same way as creation. The payer stays the same unless
	// a new (authorized) payer is provided.
	// Remember whether the client sent includeInBudget. Validation below fills in a default,
	// which would otherwise re-include an excluded expense on a plain edit.
	includeInBudgetSent := input.IncludeInBudget != nil
	sanitizeExpenseInput(&input)
	if input.UserID == "" {
		input.UserID = existingExpense.UserID
	}
	if herr := validateExpenseShape(&input); herr != nil {
		respondError(c, herr)
		return
	}
	if herr := authorizeExpense(database.DB, currentUserId, &input); herr != nil {
		respondError(c, herr)
		return
	}

	keepOwnBudgetChoice(currentUserId, input.Splits, existingExpense.Splits)

	// Transaction for atomicity
	err := database.DB.Transaction(func(tx *gorm.DB) error {
		// Update primary fields
		existingExpense.Amount = input.Amount
		existingExpense.Description = input.Description
		existingExpense.Note = input.Note
		existingExpense.Type = input.Type
		if !input.ExpenseDate.IsZero() {
			existingExpense.ExpenseDate = input.ExpenseDate
		}
		existingExpense.CategoryID = input.CategoryID
		existingExpense.GroupID = input.GroupID
		existingExpense.UserID = input.UserID // already authorized above
		if includeInBudgetSent {
			existingExpense.IncludeInBudget = input.IncludeInBudget
		}

		// Delete ALL existing splits for this expense
		if err := tx.Where("expense_id = ?", expenseId).Delete(&models.ExpenseSplit{}).Error; err != nil {
			return err
		}

		// If PERSONAL, splits stay empty. If SPLIT, we replace with incoming splits.
		if existingExpense.Type != "PERSONAL" && len(input.Splits) > 0 {
			for i := range input.Splits {
				input.Splits[i].ExpenseID = expenseId
				input.Splits[i].ID = "" // Ensure BeforeCreate generates new IDs
			}
			if err := tx.Create(&input.Splits).Error; err != nil {
				return err
			}
			existingExpense.Splits = input.Splits
		} else {
			existingExpense.Splits = nil
		}

		// Save top-level expense fields
		if err := tx.Save(&existingExpense).Error; err != nil {
			return err
		}
		return nil
	})

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update expense: " + err.Error()})
		return
	}

	// Reload the updated expense with all details
	var updatedExpense models.Expense
	if err := database.DB.
		Preload("Splits.User").
		Preload("Category").
		Preload("Group").
		First(&updatedExpense, "id = ?", expenseId).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to load updated expense: " + err.Error()})
		return
	}

	// Notify all users who were/are relevant to this expense
	userIDs := make(map[string]bool)
	userIDs[updatedExpense.UserID] = true
	userIDs[currentUserId] = true
	for _, s := range updatedExpense.Splits {
		userIDs[s.UserID] = true
	}
	if updatedExpense.GroupID != nil {
		var gMembers []string
		database.DB.Model(&models.GroupMember{}).Where("group_id = ?", *updatedExpense.GroupID).Pluck("user_id", &gMembers)
		for _, mid := range gMembers {
			userIDs[mid] = true
		}
	}

	// Also notify userIDs that were in the OLD version if they were removed
	for _, s := range existingExpense.Splits {
		userIDs[s.UserID] = true
	}

	var friendRows []struct{ UserID string }
	database.DB.Raw(`
    	SELECT u.id as user_id FROM friendships f
    	JOIN users u ON u.id = f.friend_id
    	WHERE f.user_id = ? AND f.status = 'ACCEPTED'
    	UNION
    	SELECT u.id as user_id FROM friendships f
    	JOIN users u ON u.id = f.user_id
    	WHERE f.friend_id = ? AND f.status = 'ACCEPTED'
	`, updatedExpense.UserID, updatedExpense.UserID).Scan(&friendRows)

	for _, f := range friendRows {
		userIDs[f.UserID] = true
	}

	var targets []string
	for id := range userIDs {
		targets = append(targets, id)
	}
	websocket.AppHub.BroadcastToUsers(targets, []byte(`{"event":"REFETCH_EXPENSES"}`))

	c.JSON(http.StatusOK, updatedExpense)
}
