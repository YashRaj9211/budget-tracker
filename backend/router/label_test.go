package router_test

import (
	"fmt"
	"testing"
)

func TestLabelSync(t *testing.T) {
	a := newAPI(t)
	me, other := a.signup("labels"), a.signup("stranger")

	sync := func(u user, changes ...map[string]any) []any {
		t.Helper()
		code, body := a.call("POST", "/labels/sync", u.Token, map[string]any{"changes": changes})
		a.expect("sync", 200, code)
		return body.(map[string]any)["labels"].([]any)
	}
	show := func(rows []any) string {
		out := ""
		for _, r := range rows {
			m := r.(map[string]any)
			out += fmt.Sprintf("%s:%s:%v:%v;", m["kind"], m["name"], m["deleted"], m["details"])
		}
		return out
	}
	check := func(rows []any, want string) {
		t.Helper()
		if got := show(rows); got != want {
			t.Fatalf("got %q, want %q", got, want)
		}
	}

	check(sync(me, map[string]any{"kind": "METHOD", "name": " HDFC UPI ", "details": map[string]any{"a": 1}}),
		"METHOD:HDFC UPI:false:map[a:1];")
	// Removing it keeps the details; the name matches whatever the case.
	check(sync(me, map[string]any{"kind": "METHOD", "name": "hdfc upi", "deleted": true}),
		"METHOD:hdfc upi:true:map[a:1];")
	// A first upload from another device does not bring it back.
	check(sync(me, map[string]any{"kind": "METHOD", "name": "HDFC UPI", "ifAbsent": true}),
		"METHOD:hdfc upi:true:map[a:1];")
	// Adding it on purpose does.
	check(sync(me, map[string]any{"kind": "METHOD", "name": "HDFC UPI"}),
		"METHOD:HDFC UPI:false:map[a:1];")
	// Each user sees only their own.
	check(sync(other), "")

	for _, bad := range []map[string]any{
		{"kind": "NOPE", "name": "x"},
		{"kind": "METHOD", "name": "  "},
	} {
		code, _ := a.call("POST", "/labels/sync", me.Token, map[string]any{"changes": []any{bad}})
		a.expect("bad change", 400, code)
	}
	code, _ := a.call("POST", "/labels/sync", "", map[string]any{})
	a.expect("no token", 401, code)
}
