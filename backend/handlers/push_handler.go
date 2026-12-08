package handlers

import (
	"net/http"

	"splitwise-go/database"
	"splitwise-go/models"
	"splitwise-go/services"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"gorm.io/gorm/clause"
)

type subscribeInput struct {
	Endpoint string `json:"endpoint" binding:"required"`
	Keys     struct {
		P256dh string `json:"p256dh" binding:"required"`
		Auth   string `json:"auth" binding:"required"`
	} `json:"keys" binding:"required"`
}

// GetVapidPublicKey returns the public key the browser needs to subscribe.
func GetVapidPublicKey(c *gin.Context) {
	key := services.VAPIDPublicKey()
	if key == "" {
		c.JSON(http.StatusServiceUnavailable, gin.H{"error": "Push notifications are not configured"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"publicKey": key})
}

// SubscribePush registers (or re-assigns) a device for the signed-in user. The
// endpoint is unique, so re-subscribing never creates duplicates; if the same
// browser is later used by another account the row moves to that account.
func SubscribePush(c *gin.Context) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}
	var in subscribeInput
	if err := c.ShouldBindJSON(&in); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	sub := models.PushSubscription{
		ID:        uuid.NewString(),
		UserID:    userID,
		Endpoint:  in.Endpoint,
		P256dh:    in.Keys.P256dh,
		Auth:      in.Keys.Auth,
		UserAgent: c.GetHeader("User-Agent"),
	}
	err := database.DB.Clauses(clause.OnConflict{
		Columns:   []clause.Column{{Name: "endpoint"}},
		DoUpdates: clause.AssignmentColumns([]string{"user_id", "p256dh", "auth", "user_agent"}),
	}).Create(&sub).Error
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save subscription"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "Subscribed"})
}

// UnsubscribePush removes one of the caller's own devices.
func UnsubscribePush(c *gin.Context) {
	userID, ok := requireUserID(c)
	if !ok {
		return
	}
	var in struct {
		Endpoint string `json:"endpoint" binding:"required"`
	}
	if err := c.ShouldBindJSON(&in); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	database.DB.Where("user_id = ? AND endpoint = ?", userID, in.Endpoint).Delete(&models.PushSubscription{})
	c.JSON(http.StatusOK, gin.H{"message": "Unsubscribed"})
}
