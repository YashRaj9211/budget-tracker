package services

import (
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"math/big"
	"os"
	"strings"
	"time"

	"splitwise-go/database"
	"splitwise-go/models"

	"gorm.io/gorm"
)

const (
	otpLifetime = 10 * time.Minute
	// MaxOTPAttempts is how many guesses one code allows, right or wrong.
	MaxOTPAttempts = 5

	// The mobile app offers "Resend" after 30 seconds, so the gap must not be longer.
	otpRequestGap     = 30 * time.Second
	maxOTPPerHour     = 5
	maxPasswordTries  = 10
	passwordTryWindow = 15 * time.Minute
)

var (
	ErrOTPInvalid = errors.New("invalid code")
	ErrOTPExpired = errors.New("code expired")
	ErrOTPLocked  = errors.New("too many wrong codes")
)

func normalizeEmail(email string) string {
	return strings.ToLower(strings.TrimSpace(email))
}

// HashOTP returns what is stored for a code. It is keyed with the server secret because a
// plain hash of a 6-digit code can be reversed by trying all million codes.
func HashOTP(email, code string) string {
	mac := hmac.New(sha256.New, []byte(os.Getenv("JWT_SECRET")))
	mac.Write([]byte("otp:" + normalizeEmail(email) + ":" + code))
	return hex.EncodeToString(mac.Sum(nil))
}

// IssueOTP replaces any earlier code for the email and returns the new one.
func IssueOTP(email string) (string, error) {
	email = normalizeEmail(email)
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		return "", err
	}
	code := fmt.Sprintf("%06d", n.Int64())

	err = database.DB.Transaction(func(tx *gorm.DB) error {
		if err := tx.Where("LOWER(email) = ?", email).Delete(&models.OTP{}).Error; err != nil {
			return err
		}
		return tx.Create(&models.OTP{
			Email:     email,
			Code:      HashOTP(email, code),
			ExpiresAt: time.Now().Add(otpLifetime),
		}).Error
	})
	return code, err
}

// ConsumeOTP checks a code and, when it is right, deletes it so it works only once.
// The guess is counted before the code is compared, in one UPDATE, so parallel guesses
// cannot get past MaxOTPAttempts.
func ConsumeOTP(email, code string) error {
	email = normalizeEmail(email)

	var rows []models.OTP
	if err := database.DB.Raw(`
		UPDATE otps SET attempts = attempts + 1
		WHERE LOWER(email) = ? AND attempts < ? AND expires_at > ?
		RETURNING *`, email, MaxOTPAttempts, time.Now()).Scan(&rows).Error; err != nil {
		return err
	}

	if len(rows) == 0 {
		var last models.OTP
		err := database.DB.Where("LOWER(email) = ?", email).Order("created_at desc").First(&last).Error
		switch {
		case errors.Is(err, gorm.ErrRecordNotFound):
			return ErrOTPInvalid
		case err != nil:
			return err
		case last.Attempts >= MaxOTPAttempts:
			return ErrOTPLocked
		}
		return ErrOTPExpired
	}

	want := []byte(HashOTP(email, code))
	for _, row := range rows {
		if !hmac.Equal([]byte(row.Code), want) {
			continue
		}
		res := database.DB.Where("id = ?", row.ID).Delete(&models.OTP{})
		if res.Error != nil {
			return res.Error
		}
		if res.RowsAffected == 0 { // another request used it first
			return ErrOTPInvalid
		}
		return nil
	}
	return ErrOTPInvalid
}

// allow counts one event for key and reports whether it is within limit per window.
// Counting and checking happen in one statement, so parallel requests cannot slip through.
func allow(key string, limit int, window time.Duration) (bool, error) {
	now := time.Now()
	cutoff := now.Add(-window)
	var count int
	err := database.DB.Raw(`
		INSERT INTO auth_throttles (key, count, window_start) VALUES (?, 1, ?)
		ON CONFLICT (key) DO UPDATE SET
			count = CASE WHEN auth_throttles.window_start <= ? THEN 1 ELSE auth_throttles.count + 1 END,
			window_start = CASE WHEN auth_throttles.window_start <= ? THEN EXCLUDED.window_start ELSE auth_throttles.window_start END
		RETURNING count`, key, now, cutoff, cutoff).Scan(&count).Error
	if err != nil {
		return false, err
	}
	return count <= limit, nil
}

// throttleKey hashes the email so a key always fits the column, however long the input is.
func throttleKey(kind, email string) string {
	sum := sha256.Sum256([]byte(normalizeEmail(email)))
	return kind + ":" + hex.EncodeToString(sum[:])
}

// AllowOTPRequest limits how often a code can be requested for one email. Without it,
// asking for a new code would reset the guess count.
func AllowOTPRequest(email string) (bool, error) {
	// Old counters are useless once every window has passed.
	database.DB.Exec("DELETE FROM auth_throttles WHERE window_start < ?", time.Now().Add(-24*time.Hour))

	// Short gap first, so an impatient double tap does not use up the hourly allowance.
	ok, err := allow(throttleKey("otp-gap", email), 1, otpRequestGap)
	if err != nil || !ok {
		return false, err
	}
	return allow(throttleKey("otp-hour", email), maxOTPPerHour, time.Hour)
}

// AllowPasswordAttempt limits password guesses for one email.
func AllowPasswordAttempt(email string) (bool, error) {
	return allow(throttleKey("password", email), maxPasswordTries, passwordTryWindow)
}

// ResetPasswordAttempts clears the count after a successful sign-in.
func ResetPasswordAttempts(email string) {
	database.DB.Exec("DELETE FROM auth_throttles WHERE key = ?", throttleKey("password", email))
}
