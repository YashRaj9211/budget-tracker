package router

import (
	"splitwise-go/handlers"

	"github.com/gin-gonic/gin"
)

func LabelRouter(r *gin.RouterGroup) {
	r.POST("/labels/sync", handlers.SyncLabels)
}
