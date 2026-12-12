package router_test

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	"splitwise-go/models"
	"splitwise-go/services"
)

// public calls POST /api/_public/v1/users/<path>.
func (a *api) public(path string, body any) (int, map[string]any) {
	var buf bytes.Buffer
	_ = json.NewEncoder(&buf).Encode(body)
	req := httptest.NewRequest(http.MethodPost, "/api/_public/v1/users/"+path, &buf)
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	a.engine.ServeHTTP(w, req)
	var out map[string]any
	_ = json.Unmarshal(w.Body.Bytes(), &out)
	return w.Code, out
}

func (a *api) emailOf(u user) string {
	a.t.Helper()
	var m models.User
	if err := a.db.First(&m, "id = ?", u.ID).Error; err != nil {
		a.t.Fatal(err)
	}
	return m.Email
}

func (a *api) issue(email string) string {
	a.t.Helper()
	code, err := services.IssueOTP(email)
	if err != nil {
		a.t.Fatal(err)
	}
	return code
}

// wrongCode returns a 6-digit code that is not the given one.
func wrongCode(code string) string {
	if code == "000000" {
		return "000001"
	}
	return "000000"
}

func TestLoginCodeAllowsOnlyFiveGuesses(t *testing.T) {
	a := newAPI(t)
	email := a.emailOf(a.signup("alice"))

	code := a.issue(email)
	for i := 1; i <= services.MaxOTPAttempts; i++ {
		status, _ := a.public("verify-otp", map[string]any{"email": email, "code": wrongCode(code)})
		a.expect(fmt.Sprintf("wrong guess %d", i), 400, status)
	}
	status, out := a.public("verify-otp", map[string]any{"email": email, "code": code})
	a.expect("right code after five wrong ones", 400, status)
	if out["token"] != nil {
		t.Error("a locked code returned a token")
	}

	// A new code works, once, whatever the case of the email.
	code = a.issue(email)
	status, out = a.public("verify-otp", map[string]any{"email": "  " + email, "code": code})
	a.expect("new code", 200, status)
	if out["token"] == nil {
		t.Error("no token for a right code")
	}
	status, _ = a.public("verify-otp", map[string]any{"email": email, "code": code})
	a.expect("code used twice", 400, status)

	// An expired code does not work.
	code = a.issue(email)
	a.db.Model(&models.OTP{}).Where("email = ?", email).Update("expires_at", time.Now().Add(-time.Minute))
	status, _ = a.public("verify-otp", map[string]any{"email": email, "code": code})
	a.expect("expired code", 400, status)
}

func TestParallelGuessesAreAllCounted(t *testing.T) {
	a := newAPI(t)
	email := a.emailOf(a.signup("alice"))
	code := a.issue(email)

	var wg sync.WaitGroup
	for range 40 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_ = services.ConsumeOTP(email, wrongCode(code))
		}()
	}
	wg.Wait()

	var otp models.OTP
	if err := a.db.First(&otp, "email = ?", email).Error; err != nil {
		t.Fatal(err)
	}
	if otp.Attempts != services.MaxOTPAttempts {
		t.Errorf("want %d counted guesses, got %d", services.MaxOTPAttempts, otp.Attempts)
	}
	if err := services.ConsumeOTP(email, code); err != services.ErrOTPLocked {
		t.Errorf("want the code locked, got %v", err)
	}
}

func TestSignupCodeAllowsOnlyFiveGuesses(t *testing.T) {
	a := newAPI(t)
	email := "new@example.com"
	code := a.issue(email)
	body := func(c string) map[string]any {
		return map[string]any{"email": email, "name": "New", "username": "newuser", "password": "password123", "code": c}
	}

	// A rejected form must not use up the code.
	short := body(code)
	short["password"] = "abc"
	status, _ := a.public("signup", short)
	a.expect("short password", 400, status)

	for range services.MaxOTPAttempts {
		status, _ = a.public("signup", body(wrongCode(code)))
		a.expect("wrong signup code", 400, status)
	}
	status, _ = a.public("signup", body(code))
	a.expect("right signup code after five wrong ones", 400, status)

	status, _ = a.public("signup", body(a.issue(email)))
	a.expect("signup with a new code", 200, status)
}

func TestCodeRequestsAreLimited(t *testing.T) {
	a := newAPI(t)
	t.Setenv("RESEND_API_KEY", "") // never send a real email; the request then ends in 500
	email := a.emailOf(a.signup("alice"))
	request := func() int {
		status, _ := a.public("request-otp", map[string]any{"email": email})
		return status
	}
	passGap := func() {
		a.db.Exec("UPDATE auth_throttles SET window_start = window_start - interval '31 seconds' WHERE key LIKE 'otp-gap:%'")
	}

	a.expect("first request", 500, request())
	a.expect("second request straight away", 429, request())
	for i := 2; i <= 5; i++ {
		passGap()
		a.expect(fmt.Sprintf("request %d", i), 500, request())
	}
	passGap()
	a.expect("sixth request in an hour", 429, request())

	a.db.Exec("UPDATE auth_throttles SET window_start = window_start - interval '61 minutes'")
	a.expect("request after an hour", 500, request())
}

func TestPasswordAttemptsAreLimited(t *testing.T) {
	a := newAPI(t)
	email := a.emailOf(a.signup("alice"))
	login := func(email, password string) int {
		status, _ := a.public("login", map[string]any{"email": email, "password": password})
		return status
	}

	for range 9 {
		a.expect("wrong password", 400, login(email, "nope-nope"))
	}
	a.expect("right password resets the count", 200, login(email, "password123"))

	for range 10 {
		a.expect("wrong password", 400, login(email, "nope-nope"))
		a.expect("unknown email", 400, login("nobody@example.com", "nope-nope"))
	}
	a.expect("right password while limited", 429, login(email, "password123"))
	a.expect("unknown email is limited the same way", 429, login("nobody@example.com", "nope-nope"))

	status, _ := a.public("verify-otp", map[string]any{"email": email, "code": a.issue(email)})
	a.expect("email code still works while the password is limited", 200, status)

	a.db.Exec("UPDATE auth_throttles SET window_start = window_start - interval '16 minutes'")
	a.expect("right password after the wait", 200, login(email, "password123"))
}

func TestLoginCodesAreNotStoredInPlainText(t *testing.T) {
	a := newAPI(t)
	code := a.issue("x@example.com")
	var otp models.OTP
	if err := a.db.First(&otp, "email = ?", "x@example.com").Error; err != nil {
		t.Fatal(err)
	}
	if otp.Code == code || otp.Code != services.HashOTP("x@example.com", code) {
		t.Errorf("stored code is not the hash: %q", otp.Code)
	}
}

// findKeys returns the path of every object key in names, at any depth.
func findKeys(v any, path string, names ...string) []string {
	var found []string
	switch x := v.(type) {
	case map[string]any:
		for k, child := range x {
			for _, n := range names {
				if k == n {
					found = append(found, path+"."+k)
				}
			}
			found = append(found, findKeys(child, path+"."+k, names...)...)
		}
	case []any:
		for i, child := range x {
			found = append(found, findKeys(child, fmt.Sprintf("%s[%d]", path, i), names...)...)
		}
	}
	return found
}

func TestOtherUsersContactDetailsAreHidden(t *testing.T) {
	a := newAPI(t)
	alice, bob, carol := a.signup("alice"), a.signup("bob"), a.signup("carol")
	a.db.Model(&models.User{}).Where("1 = 1").Update("phone", "+919999999999")
	a.befriend(alice, bob)

	// Carol has not accepted anything; a request to her must reveal nothing private.
	code, _ := a.call("POST", "/friendships/send", alice.Token, map[string]any{"identifier": a.emailOf(carol)})
	a.expect("send friend request", 200, code)
	_, pending := a.call("GET", "/friendships", alice.Token, nil)
	if len(asList(pending)) != 2 {
		t.Fatalf("want 2 friendships, got %v", pending)
	}

	_, group := a.call("POST", "/groups", alice.Token, map[string]any{"name": "Trip", "memberIds": []string{bob.ID}})
	gid := asMap(group)["id"].(string)
	body := map[string]any{"amount": "100", "description": "hotel", "type": "SPLIT", "groupId": gid, "splits": []any{split(alice.ID, "50"), split(bob.ID, "50")}}
	_, created := a.call("POST", "/expenses", alice.Token, body)
	_, updated := a.call("PUT", "/expenses/"+asMap(created)["id"].(string), alice.Token, body)

	responses := map[string]any{"POST /groups": group, "POST /expenses": created, "PUT /expenses/:id": updated}
	for _, p := range []string{"/friendships", "/friends", "/groups", "/groups/" + gid, "/groups/" + gid + "/members", "/split/overview", "/expenses", "/dashboard/friends", "/dashboard/expenses"} {
		code, out := a.call("GET", p, alice.Token, nil)
		a.expect("GET "+p, 200, code)
		responses["GET "+p] = out
	}
	for name, out := range responses {
		if found := findKeys(out, "", "email", "phone"); len(found) > 0 {
			t.Errorf("%s exposes %v", name, found)
		}
	}

	// People still see who they are dealing with, and their own details.
	if findKeys(responses["GET /groups/"+gid+"/members"], "", "username") == nil {
		t.Error("group members lost their username")
	}
	_, me := a.public("login", map[string]any{"email": a.emailOf(alice), "password": "password123"})
	if own := asMap(me["user"]); own["email"] == nil || own["phone"] == nil {
		t.Errorf("login no longer returns the user's own contact details: %v", own)
	}
}

func TestPersonalEntriesCannotBeRecordedForSomeoneElse(t *testing.T) {
	a := newAPI(t)
	alice, bob := a.signup("alice"), a.signup("bob")
	a.befriend(alice, bob)
	_, g := a.call("POST", "/groups", alice.Token, map[string]any{"name": "Trip", "memberIds": []string{bob.ID}})
	gid := asMap(g)["id"].(string)

	for _, typ := range []string{"PERSONAL", "INCOME"} {
		body := map[string]any{"amount": "900", "description": "x", "type": typ, "groupId": gid, "userId": bob.ID}
		code, _ := a.call("POST", "/expenses", alice.Token, body)
		a.expect(typ+" for bob by alice", 403, code)

		body["userId"] = alice.ID
		code, _ = a.call("POST", "/expenses", alice.Token, body)
		a.expect(typ+" for alice by alice", 201, code)
	}

	// Nor by turning bob's shared expense into a personal one.
	_, out := a.call("POST", "/expenses", alice.Token, map[string]any{"amount": "100", "description": "hotel", "type": "SPLIT", "groupId": gid, "userId": bob.ID, "splits": []any{split(alice.ID, "50"), split(bob.ID, "50")}})
	code, _ := a.call("PUT", "/expenses/"+asMap(out)["id"].(string), alice.Token, map[string]any{"amount": "900", "description": "x", "type": "PERSONAL", "groupId": gid})
	a.expect("turn bob's split into his personal expense", 403, code)

	var n int64
	a.db.Model(&models.Expense{}).Where("user_id = ? AND type <> 'SPLIT'", bob.ID).Count(&n)
	if n != 0 {
		t.Errorf("bob's ledger has %d entries he did not make", n)
	}
}
