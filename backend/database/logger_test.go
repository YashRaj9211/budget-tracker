package database

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"testing"
	"time"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

type memoryWriter struct{ lines []string }

func (w *memoryWriter) Printf(format string, args ...any) {
	w.lines = append(w.lines, fmt.Sprintf(format, args...))
}

// Login codes, password hashes and amounts are query values, so they must never be logged.
func TestLoggerLeavesOutValues(t *testing.T) {
	w := &memoryWriter{}
	l := newLogger(w)

	sql := func() (string, int64) { return "SELECT 1", 1 }
	l.Trace(context.Background(), time.Now(), sql, nil)
	if len(w.lines) != 0 {
		t.Errorf("a normal query was logged: %v", w.lines)
	}

	filter, ok := l.(gorm.ParamsFilter)
	if !ok {
		t.Fatal("logger does not filter values")
	}
	query, params := filter.ParamsFilter(context.Background(), "INSERT INTO otps (code) VALUES ($1)", "123456")
	logged := postgres.Dialector{Config: &postgres.Config{}}.Explain(query, params...)
	l.Trace(context.Background(), time.Now(), func() (string, int64) { return logged, 0 }, errors.New("boom"))

	out := strings.Join(w.lines, "\n")
	if !strings.Contains(out, "INSERT INTO otps") || !strings.Contains(out, "boom") {
		t.Errorf("a failed query should still be logged: %q", out)
	}
	if strings.Contains(out, "123456") {
		t.Errorf("a value reached the log: %q", out)
	}
}
