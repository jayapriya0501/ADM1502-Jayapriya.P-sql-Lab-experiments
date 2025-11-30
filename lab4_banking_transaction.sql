-- Lab 4: Banking Transaction Simulation #postgres
-- Sections:
-- a) START TRANSACTION
-- b) Deduct ₹500 from Account A and add ₹500 to Account B
-- c) Display the intermediate result using SELECT
-- d) Use COMMIT to save the transaction
-- e) Repeat the steps but use ROLLBACK instead of COMMIT and show the difference

DROP TABLE IF EXISTS Account;
CREATE TABLE Account (
    account_id SERIAL PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
);

-- Insert initial data (safe to re-run)
INSERT INTO Account (account_holder, balance) VALUES
('Account A', 10000.00),
('Account B', 5000.00)
ON CONFLICT DO NOTHING;

-- Display initial state
SELECT 'Initial State' as status, * FROM Account;

-- Successful transfer using COMMIT
-- a) START TRANSACTION
START TRANSACTION;
-- b) Deduct ₹500 from Account A and add ₹500 to Account B
UPDATE Account SET balance = balance - 500 WHERE account_holder = 'Account A';
UPDATE Account SET balance = balance + 500 WHERE account_holder = 'Account B';
-- c) Display the intermediate result using SELECT
SELECT 'After transfer (before COMMIT)' as status, * FROM Account;
-- d) Use COMMIT to save the transaction
COMMIT;
SELECT 'After COMMIT - changes saved' as status, * FROM Account;

-- Failed transfer with ROLLBACK
-- a) START TRANSACTION
START TRANSACTION;
-- b) Deduct ₹500 from Account A and add ₹500 to Account B
UPDATE Account SET balance = balance - 500 WHERE account_holder = 'Account A';
UPDATE Account SET balance = balance + 500 WHERE account_holder = 'Account B';
-- c) Display the intermediate result using SELECT
SELECT 'After transfer (before ROLLBACK)' as status, * FROM Account;
-- e) Use ROLLBACK instead of COMMIT and show the difference
ROLLBACK;
SELECT 'After ROLLBACK - changes discarded' as status, * FROM Account;
