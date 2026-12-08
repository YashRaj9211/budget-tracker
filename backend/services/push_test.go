package services

import (
	"context"
	"io"
	"net/http"
	"strings"
	"sync"
	"testing"

	"splitwise-go/models"
	"splitwise-go/testutil"
)

func TestNotifyUsersFanOutAndCleanup(t *testing.T) {
	db := testutil.NewDB(t, true)
	t.Setenv("PUSH_FORCE_ENABLE", "1")

	for _, id := range []string{"u1", "u2"} {
		if err := db.Exec(`INSERT INTO users (id, email, name, username, password) VALUES (?, ?, ?, ?, 'x')`,
			id, id+"@example.com", id, id).Error; err != nil {
			t.Fatal(err)
		}
	}
	subs := []models.PushSubscription{
		{ID: "s1", UserID: "u1", Endpoint: "https://push/ok", P256dh: "k", Auth: "a"},
		{ID: "s2", UserID: "u1", Endpoint: "https://push/gone", P256dh: "k", Auth: "a"},
		{ID: "s3", UserID: "u2", Endpoint: "https://push/other", P256dh: "k", Auth: "a"},
	}
	if err := db.Create(&subs).Error; err != nil {
		t.Fatal(err)
	}

	var mu sync.Mutex
	var hit []string
	orig := sendFunc
	t.Cleanup(func() { sendFunc = orig })
	sendFunc = func(_ context.Context, _ []byte, sub *models.PushSubscription) (*http.Response, error) {
		mu.Lock()
		hit = append(hit, sub.ID)
		mu.Unlock()
		code := http.StatusCreated
		if sub.ID == "s2" {
			code = http.StatusGone
		}
		return &http.Response{StatusCode: code, Body: io.NopCloser(strings.NewReader(""))}, nil
	}

	NotifyUser("u1", PushPayload{Title: "t", Body: "b", URL: "/"})

	if len(hit) != 2 {
		t.Fatalf("want 2 sends to u1's devices, got %v", hit)
	}
	var left int64
	db.Model(&models.PushSubscription{}).Where("id = ?", "s2").Count(&left)
	if left != 0 {
		t.Error("410 subscription should be deleted")
	}
	db.Model(&models.PushSubscription{}).Where("id IN ?", []string{"s1", "s3"}).Count(&left)
	if left != 2 {
		t.Errorf("healthy subscriptions must remain, got %d", left)
	}
}
