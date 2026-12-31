-- Whether a person counts their own share of a split in their budget. Kept per share, because
-- everyone in a split decides for themselves.
ALTER TABLE expense_splits ADD COLUMN IF NOT EXISTS include_in_budget boolean NOT NULL DEFAULT true;
