package handlers

import (
	"encoding/json"
	"net/http"
	"strings"
	"testing"

	"splitwise-go/models"
)

// The check must come before any group lookup, so it needs no database (db is nil here).
func TestOnlyTheOwnerRecordsPersonalEntries(t *testing.T) {
	group := "g1"
	for _, typ := range []models.ExpenseType{models.ExpenseTypePersonal, models.ExpenseTypeIncome} {
		for _, groupID := range []*string{nil, &group} {
			in := models.Expense{Type: typ, UserID: "victim", GroupID: groupID}
			err := authorizeExpense(nil, "attacker", &in)
			if err == nil || err.Status != http.StatusForbidden {
				t.Errorf("%s (in a group: %v): want 403, got %v", typ, groupID != nil, err)
			}
		}
	}
	if err := authorizeExpense(nil, "me", &models.Expense{Type: models.ExpenseTypePersonal}); err != nil {
		t.Errorf("own personal entry: %v", err)
	}
}

func TestUserJSONHasNoContactDetails(t *testing.T) {
	phone := "+919999999999"
	u := models.User{ID: "u1", Name: "Bob", Username: "bob", Email: "bob@example.com", Phone: &phone, Password: "hash"}
	b, err := json.Marshal(models.Friendship{User: u, Friend: u})
	if err != nil {
		t.Fatal(err)
	}
	for _, secret := range []string{"bob@example.com", phone, "hash"} {
		if strings.Contains(string(b), secret) {
			t.Errorf("response contains %q: %s", secret, b)
		}
	}
	if !strings.Contains(string(b), `"username":"bob"`) {
		t.Errorf("username is missing: %s", b)
	}
}
