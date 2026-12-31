package handlers

import (
	"time"

	"github.com/gin-gonic/gin"
)

// Downloading only what changed
//
// The expense list and the split overview accept `?since=`. A device that sends it gets
//   - cursor:   what to send as `since` next time,
//   - ids:      every expense it may see now, so it can drop the ones deleted or taken away,
//   - expenses: only those added or changed since then (all of them when `since` is empty).
// Without `since` both endpoints answer as they always did.

// changesOverlap is re-sent on every call, so that a write that was still being committed
// when the last cursor was taken is not missed. Sending a record twice does no harm.
const changesOverlap = 2 * time.Minute

type changesRequest struct {
	asked  bool
	from   time.Time // zero: send everything
	cursor string
}

// readSince must run before the queries, so that the cursor is older than what they read.
func readSince(c *gin.Context) (changesRequest, *httpError) {
	raw, asked := c.GetQuery("since")
	req := changesRequest{asked: asked, cursor: time.Now().UTC().Format(time.RFC3339Nano)}
	if !asked || raw == "" {
		return req, nil
	}
	since, err := time.Parse(time.RFC3339Nano, raw)
	if err != nil {
		return req, badRequest("since must be the cursor from the last answer")
	}
	req.from = since.Add(-changesOverlap)
	return req, nil
}
