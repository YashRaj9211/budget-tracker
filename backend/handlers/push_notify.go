package handlers

import (
	"splitwise-go/database"
	"splitwise-go/models"
	"splitwise-go/services"
)

// notifySplitParticipants pushes to everyone on a new split expense except the
// person who created it. Settle-up payments get a "paid you" message instead.
// Amounts are deliberately left out of the text: it can show on a locked screen.
func notifySplitParticipants(exp models.Expense, actorID string) {
	if exp.Type == models.ExpenseTypePersonal || len(exp.Splits) == 0 {
		return
	}
	var actor models.User
	if err := database.DB.Where("id = ?", actorID).First(&actor).Error; err != nil {
		return
	}
	var recipients []string
	for _, s := range exp.Splits {
		if s.UserID != actorID {
			recipients = append(recipients, s.UserID)
		}
	}
	p := services.PushPayload{
		URL: "/split/expense/" + exp.ID,
		Tag: "expense-" + exp.ID,
	}
	if exp.IsSettlement {
		p.Title, p.Body, p.Type = "Payment received", actor.Name+" paid you", "settlement"
	} else {
		p.Title, p.Body, p.Type = "New split expense", actor.Name+" added \""+exp.Description+"\"", "split_added"
	}
	services.NotifyUsers(recipients, p)
}
