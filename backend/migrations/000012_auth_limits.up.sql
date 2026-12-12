-- Login codes: count wrong guesses, and store an HMAC (64 hex characters) instead of the code.
-- Codes issued before this migration were stored as plain text and stop working; they only
-- lasted 10 minutes anyway.
DELETE FROM otps;
ALTER TABLE otps ALTER COLUMN code TYPE VARCHAR(64);
ALTER TABLE otps ADD COLUMN attempts INTEGER NOT NULL DEFAULT 0;

-- Counters for sign-in limits (code requests and password attempts per email).
CREATE TABLE auth_throttles (
    key          VARCHAR(320) PRIMARY KEY,
    count        INTEGER      NOT NULL,
    window_start TIMESTAMPTZ  NOT NULL
);
CREATE INDEX idx_auth_throttles_window_start ON auth_throttles (window_start);
