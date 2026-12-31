package handlers

import (
	"errors"
	"net/http"
	"regexp"
	"strings"

	"splitwise-go/models"

	"gorm.io/gorm"
)

// A phone or browser gives each new record its own ID before the upload. If the answer to
// the upload is lost (a timeout while the server wakes up, a dropped connection), the device
// sends the same record again. The server then returns the record it already saved instead of
// saving a second copy.

var clientRecordIDPattern = regexp.MustCompile(`^[A-Za-z0-9_-]{8,50}$`)

// clientRecordID returns the ID the device chose for a new record, or "" when there is none
// or it is not usable. Without an ID the server picks one and a repeat cannot be told apart.
func clientRecordID(raw string) string {
	raw = strings.TrimSpace(raw)
	if clientRecordIDPattern.MatchString(raw) {
		return raw
	}
	return ""
}

func idTaken() *httpError {
	return &httpError{http.StatusConflict, "This id is already used by another record"}
}

// canSeeExpense is true for the payer, for a member of the expense's group, and for anyone
// who owes a share.
func canSeeExpense(db *gorm.DB, callerID string, exp *models.Expense) (bool, error) {
	if exp.UserID == callerID {
		return true, nil
	}
	if exp.GroupID != nil {
		if ok, err := isGroupMember(db, *exp.GroupID, callerID); err != nil || ok {
			return ok, err
		}
	}
	var n int64
	err := db.Model(&models.ExpenseSplit{}).
		Where("expense_id = ? AND user_id = ?", exp.ID, callerID).
		Count(&n).Error
	return n > 0, err
}

// loadExpense reads an expense with what the create endpoint returns.
func loadExpense(db *gorm.DB, id string) (models.Expense, error) {
	var exp models.Expense
	err := db.
		Preload("Splits.User").
		Preload("Category").
		Preload("Group").
		First(&exp, "id = ?", id).Error
	return exp, err
}

// findRepeatedExpense looks for an expense the caller already saved under this ID.
// It returns nil when the ID is free. An ID that belongs to a record the caller cannot see
// gets an error that does not say anything about that record.
func findRepeatedExpense(db *gorm.DB, callerID, id string) (*models.Expense, *httpError) {
	exp, err := loadExpense(db, id)
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	if err != nil {
		return nil, serverError(err)
	}
	ok, err := canSeeExpense(db, callerID, &exp)
	if err != nil {
		return nil, serverError(err)
	}
	if !ok {
		return nil, idTaken()
	}
	return &exp, nil
}

// findRepeatedGroup is the same for groups: only members may get it back.
func findRepeatedGroup(db *gorm.DB, callerID, id string) (*models.Group, *httpError) {
	var group models.Group
	err := db.Preload("Members.User").First(&group, "id = ?", id).Error
	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, nil
	}
	if err != nil {
		return nil, serverError(err)
	}
	ok, err := isGroupMember(db, group.ID, callerID)
	if err != nil {
		return nil, serverError(err)
	}
	if !ok {
		return nil, idTaken()
	}
	return &group, nil
}
