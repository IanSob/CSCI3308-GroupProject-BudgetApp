CREATE TABLE IF NOT EXISTS users
(
    username VARCHAR(50) PRIMARY KEY NOT NULL,
    email VARCHAR(300) UNIQUE NOT NULL,
    name VARCHAR(50) NOT NULL,
    password VARCHAR(60) NOT NULL
);

-- Email verification fields
ALTER TABLE users
ADD COLUMN IF NOT EXISTS email_verified BOOLEAN DEFAULT FALSE;

ALTER TABLE users
ADD COLUMN IF NOT EXISTS verification_token TEXT;

ALTER TABLE users
ADD COLUMN IF NOT EXISTS verification_token_expires TIMESTAMP;

-- User savings table
CREATE TABLE IF NOT EXISTS userSavings
(
    savingsID SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    accountName VARCHAR(50) NOT NULL,
    amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (username) REFERENCES users(username) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Upgrade Docker volumes created before users could add multiple savings accounts.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM pg_attribute
        WHERE attrelid = 'usersavings'::regclass
          AND attname = 'savings' AND NOT attisdropped
    ) AND NOT EXISTS (
        SELECT 1 FROM pg_attribute
        WHERE attrelid = 'usersavings'::regclass
          AND attname = 'amount' AND NOT attisdropped
    ) THEN
        ALTER TABLE userSavings RENAME COLUMN savings TO amount;
        ALTER TABLE userSavings
            ADD COLUMN savingsID SERIAL,
            ADD COLUMN accountName VARCHAR(50) NOT NULL DEFAULT 'Savings';
        UPDATE userSavings SET amount = 0 WHERE amount IS NULL;
        ALTER TABLE userSavings
            ALTER COLUMN amount SET DEFAULT 0,
            ALTER COLUMN amount SET NOT NULL,
            ALTER COLUMN accountName DROP DEFAULT,
            DROP CONSTRAINT usersavings_pkey,
            ADD PRIMARY KEY (savingsID),
            ADD FOREIGN KEY (username) REFERENCES users(username) ON UPDATE CASCADE ON DELETE CASCADE NOT VALID;
    END IF;
END;
$$;

-- User income table
CREATE TABLE IF NOT EXISTS userIncome
(
    incomeID SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    incomeName VARCHAR(50) NOT NULL,
    incomeType VARCHAR(50) NOT NULL,
    amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE ON UPDATE CASCADE
);
ALTER TABLE userIncome
ADD COLUMN IF NOT EXISTS hoursPerWeek DECIMAL(5,2)
    CHECK (hoursPerWeek IS NULL OR (hoursPerWeek > 0 AND hoursPerWeek <= 168));

-- User expenses table
CREATE TABLE IF NOT EXISTS expenses
(
    expense_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    expense_name VARCHAR(100) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE ON UPDATE CASCADE
);

ALTER TABLE expenses 
ADD COLUMN IF NOT EXISTS savingsid INTEGER;

-- Recurring expenses schedules
CREATE TABLE IF NOT EXISTS recurring_expenses
(
    recurring_expense_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL REFERENCES users(username) ON DELETE CASCADE ON UPDATE CASCADE,
    expense_name VARCHAR(100) NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    category VARCHAR(50) NOT NULL,
    frequency VARCHAR(20) NOT NULL
        CHECK (frequency IN ('weekly', 'biweekly', 'monthly', 'yearly')),
    start_date DATE NOT NULL,
    next_due_date DATE NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Tracks generated recurring payments to prevent duplicates
CREATE TABLE IF NOT EXISTS recurring_expense_payments
(
    payment_id SERIAL PRIMARY KEY,
    recurring_expense_id INTEGER NOT NULL
        REFERENCES recurring_expenses(recurring_expense_id) ON DELETE CASCADE,
    due_date DATE NOT NULL,
    expense_id INTEGER NOT NULL
        REFERENCES expenses(expense_id) ON DELETE CASCADE,
    UNIQUE (recurring_expense_id, due_date)
);