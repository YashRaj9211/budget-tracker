CREATE TABLE IF NOT EXISTS push_subscriptions (
    id           varchar(50)  PRIMARY KEY,
    user_id      varchar(50)  NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    endpoint     text         NOT NULL UNIQUE,
    p256dh       text         NOT NULL,
    auth         text         NOT NULL,
    user_agent   text,
    created_at   timestamptz  NOT NULL DEFAULT now(),
    last_used_at timestamptz
);
CREATE INDEX IF NOT EXISTS idx_push_subscriptions_user ON push_subscriptions (user_id);
