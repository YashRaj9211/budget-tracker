package services

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"

	"splitwise-go/models"
	"splitwise-go/testutil"

	webpush "github.com/SherClockHolmes/webpush-go"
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

// The library adds "mailto:" itself, so whichever way VAPID_SUBJECT is written, the signed
// token must carry it exactly once. Apple rejects anything else.
func TestPushTokenSubject(t *testing.T) {
	priv, pub, err := webpush.GenerateVAPIDKeys()
	if err != nil {
		t.Fatal(err)
	}
	t.Setenv("VAPID_PUBLIC_KEY", pub)
	t.Setenv("VAPID_PRIVATE_KEY", priv)

	var auth string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		auth = r.Header.Get("Authorization")
		w.WriteHeader(http.StatusCreated)
	}))
	defer srv.Close()

	// A valid P-256 point and a 16-byte secret, as a browser would supply.
	_, p256dh, err := webpush.GenerateVAPIDKeys()
	if err != nil {
		t.Fatal(err)
	}
	sub := &models.PushSubscription{Endpoint: srv.URL, P256dh: p256dh, Auth: base64.RawURLEncoding.EncodeToString(make([]byte, 16))}

	for env, want := range map[string]string{
		"mailto:me@site.com": "mailto:me@site.com",
		"me@site.com":        "mailto:me@site.com",
		"https://site.com":   "https://site.com",
		"":                   "mailto:admin@example.com",
	} {
		t.Setenv("VAPID_SUBJECT", env)
		resp, err := sendFunc(context.Background(), []byte("{}"), sub)
		if err != nil {
			t.Fatal(err)
		}
		resp.Body.Close()
		token, _, _ := strings.Cut(strings.TrimPrefix(auth, "vapid t="), ",")
		parts := strings.Split(token, ".")
		if len(parts) != 3 {
			t.Fatalf("unexpected Authorization header %q", auth)
		}
		raw, err := base64.RawURLEncoding.DecodeString(parts[1])
		if err != nil {
			t.Fatal(err)
		}
		var claims struct {
			Sub string `json:"sub"`
		}
		if err := json.Unmarshal(raw, &claims); err != nil {
			t.Fatal(err)
		}
		if claims.Sub != want {
			t.Errorf("VAPID_SUBJECT %q: sub = %q, want %q", env, claims.Sub, want)
		}
	}
}
