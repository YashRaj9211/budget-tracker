package mcp

import (
	"context"
	"net/http"
	"os"
	"strings"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/mark3labs/mcp-go/server"
)

var (
	McpServer *server.MCPServer
	SseServer *server.SSEServer
)

type userIDKey struct{}

// userIDFromContext returns the signed-in user that the auth middleware put on
// the request. Tools must use this, never a user ID sent in their arguments.
func userIDFromContext(ctx context.Context) (string, bool) {
	id, ok := ctx.Value(userIDKey{}).(string)
	return id, ok && id != ""
}

// withUser copies the user ID set by the auth middleware into the request
// context, where the MCP handlers (which only see the http.Request) can read it.
func withUser(h http.Handler) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID := c.GetString("userId")
		if userID == "" {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
			return
		}
		c.Request = c.Request.WithContext(context.WithValue(c.Request.Context(), userIDKey{}, userID))
		h.ServeHTTP(c.Writer, c.Request)
	}
}

// Session IDs start with the owner's user ID, so a message can only be sent
// to a stream that the same user opened.
func sessionOwnedBy(sessionID, userID string) bool {
	return strings.HasPrefix(sessionID, userID+"_")
}

func SetupMCPServer(r *gin.RouterGroup) {
	// Initialize MCP Server
	McpServer = server.NewMCPServer("divvit-mcp", "1.0.0")

	// Register tools
	RegisterTools(McpServer)

	// In a real app, this should be the full external URL to the /mcp/message endpoint
	baseURL := os.Getenv("BASE_URL")
	if baseURL == "" {
		port := os.Getenv("PORT")
		if port == "" {
			port = "3001"
		}
		baseURL = "http://localhost:" + port
	}

	// Create SSE Server linking to the message endpoint
	SseServer = server.NewSSEServer(McpServer,
		server.WithBaseURL(baseURL+"/api/_private/v1/mcp"),
		server.WithSessionIDGenerator(func(ctx context.Context, _ *http.Request) (string, error) {
			userID, _ := userIDFromContext(ctx)
			return userID + "_" + uuid.NewString(), nil
		}),
	)

	// We create a subgroup for MCP
	mcpGroup := r.Group("/mcp")
	{
		mcpGroup.GET("/sse", withUser(SseServer.SSEHandler()))
		mcpGroup.POST("/message", func(c *gin.Context) {
			if !sessionOwnedBy(c.Query("sessionId"), c.GetString("userId")) {
				c.AbortWithStatusJSON(http.StatusForbidden, gin.H{"error": "This MCP session belongs to another user"})
				return
			}
			c.Next()
		}, withUser(SseServer.MessageHandler()))
	}
}
