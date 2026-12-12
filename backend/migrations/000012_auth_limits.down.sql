DROP TABLE IF EXISTS auth_throttles;

-- Hashed codes do not fit the old column. The cut-off values never match a 6-digit code, so
-- anyone waiting on a code simply has to request a new one.
ALTER TABLE IF EXISTS otps DROP COLUMN IF EXISTS attempts;
ALTER TABLE IF EXISTS otps ALTER COLUMN code TYPE VARCHAR(10) USING LEFT(code, 10);
