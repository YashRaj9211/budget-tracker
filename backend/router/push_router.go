package router

import (
	"splitwise-go/handlers"

	"github.com/gin-gonic/gin"
)

func PushRouter(r *gin.RouterGroup) {
	r.GET("/push/vapid-public-key", handlers.GetVapidPublicKey)
	r.POST("/push/subscribe", handlers.SubscribePush)
	r.DELETE("/push/subscribe", handlers.UnsubscribePush)
}
