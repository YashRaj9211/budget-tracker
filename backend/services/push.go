package services

import (
	"context"
	"encoding/json"
	"io"
	"log"
	"net/http"
	"os"
	"strings"
	"sync"
	"time"

	"splitwise-go/database"
	"splitwise-go/models"

	webpush "github.com/SherClockHolmes/webpush-go"
)

// PushPayload is what the service worker receives. Keep it small and free of
// sensitive data: it can be shown on a locked screen.
type PushPayload struct {
	Title string `json:"title"`
	Body  string `json:"body"`
	URL   string `json:"url"`            // route to open on click
	Tag   string `json:"tag,omitempty"`  // same tag replaces an earlier notification
	Type  string `json:"type,omitempty"` // friend_request | friend_accepted | split_added | settlement
}

// pushSendTimeout bounds each send. The API is a long-running server (Render), so
// callers run NotifyUser(s) in a goroutine and the HTTP response never waits on it.
const pushSendTimeout = 10 * time.Second

func VAPIDPublicKey() string { return os.Getenv("VAPID_PUBLIC_KEY") }

func pushConfigured() bool {
	return os.Getenv("VAPID_PUBLIC_KEY") != "" && os.Getenv("VAPID_PRIVATE_KEY") != ""
}

// WarnIfPushUnconfigured logs once at startup, because without keys every push is
// skipped silently.
func WarnIfPushUnconfigured() {
	if !pushConfigured() {
		log.Println("WARNING: VAPID_PUBLIC_KEY / VAPID_PRIVATE_KEY are not set, so push notifications are off")
	}
}

// vapidSubscriber returns the contact address the way webpush-go wants it: the library
// adds "mailto:" itself, and a doubled "mailto:mailto:" makes Apple reject every push.
func vapidSubscriber() string {
	subject := strings.TrimPrefix(strings.TrimSpace(os.Getenv("VAPID_SUBJECT")), "mailto:")
	if subject == "" {
		return "admin@example.com"
	}
	return subject
}

// sendFunc is swapped in tests.
var sendFunc = func(ctx context.Context, body []byte, sub *models.PushSubscription) (*http.Response, error) {
	return webpush.SendNotificationWithContext(ctx, body, &webpush.Subscription{
		Endpoint: sub.Endpoint,
		Keys:     webpush.Keys{P256dh: sub.P256dh, Auth: sub.Auth},
	}, &webpush.Options{
		Subscriber:      vapidSubscriber(),
		VAPIDPublicKey:  os.Getenv("VAPID_PUBLIC_KEY"),
		VAPIDPrivateKey: os.Getenv("VAPID_PRIVATE_KEY"),
		TTL:             60 * 60 * 24,
		Urgency:         webpush.UrgencyNormal,
	})
}

// NotifyUsers pushes the payload to every device of each user, in parallel, and
// returns when all sends finish or time out. Call it with `go` from request handlers. It never returns an error: a failed
// push must not fail the API call that triggered it. Subscriptions the push service
// reports as gone (404/410) are deleted.
func NotifyUsers(userIDs []string, p PushPayload) {
	if len(userIDs) == 0 || (sendFunc == nil) {
		return
	}
	if !pushConfigured() && os.Getenv("PUSH_FORCE_ENABLE") == "" {
		return
	}
	body, err := json.Marshal(p)
	if err != nil {
		return
	}
	var subs []models.PushSubscription
	if err := database.DB.Where("user_id IN ?", userIDs).Find(&subs).Error; err != nil {
		log.Printf("push: load subscriptions: %v", err)
		return
	}
	if len(subs) == 0 {
		return
	}

	ctx, cancel := context.WithTimeout(context.Background(), pushSendTimeout)
	defer cancel()

	var wg sync.WaitGroup
	for i := range subs {
		wg.Add(1)
		go func(sub *models.PushSubscription) {
			defer wg.Done()
			resp, err := sendFunc(ctx, body, sub)
			if err != nil {
				log.Printf("push: send to %s failed: %v", sub.ID, err)
				return
			}
			defer resp.Body.Close()
			// Push services explain a rejection in a short body, e.g. BadJwtToken.
			reason, _ := io.ReadAll(io.LimitReader(resp.Body, 300))
			switch {
			case resp.StatusCode == http.StatusGone || resp.StatusCode == http.StatusNotFound:
				database.DB.Delete(&models.PushSubscription{}, "id = ?", sub.ID)
			case resp.StatusCode >= 200 && resp.StatusCode < 300:
				now := time.Now()
				database.DB.Model(&models.PushSubscription{}).Where("id = ?", sub.ID).Update("last_used_at", now)
			default:
				log.Printf("push: %s returned %d: %s", sub.ID, resp.StatusCode, reason)
			}
		}(&subs[i])
	}
	wg.Wait()
}

// NotifyUser is the single-recipient form of NotifyUsers.
func NotifyUser(userID string, p PushPayload) { NotifyUsers([]string{userID}, p) }
