package handlers

import (
	"encoding/json"
	"errors"
	"net/http"
	"strings"
	"unicode/utf8"

	"splitwise-go/database"
	"splitwise-go/models"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

// The names a person made for their own pickers (payment methods and categories). A device
// sends what changed on it and gets back every name, removed ones included.

const (
	maxLabelChanges = 500
	maxLabelsStored = 1000
	maxLabelName    = 100
	maxLabelDetails = 4 * 1024
)

var labelKinds = map[string]bool{"CATEGORY": true, "METHOD": true, "METHOD_DETAIL": true}

type labelChange struct {
	Kind    string          `json:"kind"`
	Name    string          `json:"name"`
	Details json.RawMessage `json:"details"`
	Deleted bool            `json:"deleted"`
	// IfAbsent is set on a device's first upload: it must not undo what other devices did.
	IfAbsent bool `json:"ifAbsent"`
}

var errTooManyLabels = errors.New("too many saved names")

func (ch labelChange) toLabel(userID string) (models.UserLabel, *httpError) {
	name := strings.TrimSpace(ch.Name)
	if !labelKinds[ch.Kind] {
		return models.UserLabel{}, badRequest("unknown kind")
	}
	if name == "" || utf8.RuneCountInString(name) > maxLabelName {
		return models.UserLabel{}, badRequest("name must be 1 to 100 characters")
	}
	if len(ch.Details) > maxLabelDetails {
		return models.UserLabel{}, badRequest("details are too large")
	}
	details := ch.Details
	if string(details) == "null" {
		details = nil
	}
	key := strings.ToLower(name)
	if utf8.RuneCountInString(key) > maxLabelName {
		return models.UserLabel{}, badRequest("name must be 1 to 100 characters")
	}
	return models.UserLabel{UserID: userID, Kind: ch.Kind, Key: key, Name: name, Details: details, Deleted: ch.Deleted}, nil
}

// SyncLabels stores the sent changes (the last write wins) and returns all of the user's names.
func SyncLabels(c *gin.Context) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}
	var input struct {
		Changes []labelChange `json:"changes"`
	}
	c.Request.Body = http.MaxBytesReader(c.Writer, c.Request.Body, 1<<20)
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request body"})
		return
	}
	if len(input.Changes) > maxLabelChanges {
		c.JSON(http.StatusBadRequest, gin.H{"error": "too many changes at once"})
		return
	}

	rows := make([]models.UserLabel, len(input.Changes))
	for i, ch := range input.Changes {
		row, herr := ch.toLabel(userID)
		if herr != nil {
			c.JSON(herr.Status, gin.H{"error": herr.Message})
			return
		}
		rows[i] = row
	}

	labels := []models.UserLabel{}
	err := database.DB.Transaction(func(tx *gorm.DB) error {
		for i := range rows {
			conflict := clause.OnConflict{
				Columns: []clause.Column{{Name: "user_id"}, {Name: "kind"}, {Name: "key"}},
			}
			if input.Changes[i].IfAbsent {
				conflict.DoNothing = true
			} else {
				conflict.DoUpdates = clause.Assignments(map[string]any{
					"name":    gorm.Expr("excluded.name"),
					"deleted": gorm.Expr("excluded.deleted"),
					// A change without details (a removal, say) keeps the stored ones.
					"details":    gorm.Expr("COALESCE(excluded.details, user_labels.details)"),
					"updated_at": gorm.Expr("excluded.updated_at"),
				})
			}
			if err := tx.Clauses(conflict).Create(&rows[i]).Error; err != nil {
				return err
			}
		}
		if err := tx.Where("user_id = ?", userID).Order("kind, key").Find(&labels).Error; err != nil {
			return err
		}
		if len(rows) > 0 && len(labels) > maxLabelsStored {
			return errTooManyLabels
		}
		return nil
	})
	if errors.Is(err, errTooManyLabels) {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to sync names"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"labels": labels})
}
