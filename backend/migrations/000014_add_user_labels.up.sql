-- Names a person made for their own pickers: payment methods and categories, so every device
-- shows the same lists. A removed name stays as a row with deleted = true, so that other
-- devices learn about the removal instead of uploading the name again.
CREATE TABLE IF NOT EXISTS user_labels (
    user_id    text         NOT NULL,
    kind       varchar(20)  NOT NULL,
    key        varchar(100) NOT NULL,
    name       varchar(100) NOT NULL,
    details    jsonb,
    deleted    boolean      NOT NULL DEFAULT false,
    updated_at timestamptz  NOT NULL DEFAULT NOW(),
    CONSTRAINT user_labels_pkey PRIMARY KEY (user_id, kind, key),
    CONSTRAINT fk_users_labels FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
