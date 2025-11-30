-- DBMS Lab Experiments - Unit 1
-- Author: Cascade AI assistant
-- This script contains runnable SQL illustrating core DBMS concepts requested in the lab brief.
-- Run sections individually as needed in your DBMS (MySQL/PostgreSQL compatible syntax).

/* ==========================================================
   1. Online Shopping database entities and constraints
   ========================================================== */
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Customer;

CREATE TABLE Customer (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    city          VARCHAR(50) NOT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Product (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50) NOT NULL,
    price         DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock_qty     INT NOT NULL CHECK (stock_qty >= 0)
);

CREATE TABLE Orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL,
    order_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount  DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customer(customer_id)
        ON DELETE CASCADE
);

-- Display all customers who placed an order
SELECT DISTINCT c.*
FROM Customer c
JOIN Orders o ON o.customer_id = c.customer_id;

/* ==========================================================
   2. DBMS architecture concepts
   ========================================================== */
-- External schema: view showing only the data needed by a UI
CREATE OR REPLACE VIEW CustomerView AS
SELECT first_name || ' ' || last_name AS full_name,
       city
FROM Customer;

-- Conceptual schema: Book entity shared across subsystems
DROP TABLE IF EXISTS Book;
CREATE TABLE Book (
    book_id      SERIAL PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    author       VARCHAR(100) NOT NULL,
    isbn         VARCHAR(13) UNIQUE,
    published_on DATE,
    price        DECIMAL(8,2) CHECK (price >= 0)
);

-- Internal schema: storage-focused definition choices (data types, constraints, defaults)
-- Example table with explicit physical considerations
DROP TABLE IF EXISTS StorageOptionsDemo;
CREATE TABLE StorageOptionsDemo (
    row_id        SERIAL PRIMARY KEY,
    payload       TEXT,
    flags         BIT(4) DEFAULT B'0000',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_flags_nonnull CHECK (flags IS NOT NULL)
);

/* ==========================================================
   3. Student Management System
   ========================================================== */
DROP TABLE IF EXISTS Student;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    dept_id    SERIAL PRIMARY KEY,
    dept_name  VARCHAR(100) NOT NULL UNIQUE,
    building   VARCHAR(50)
);

CREATE TABLE Student (
    student_id  SERIAL PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    dept_id     INT REFERENCES Department(dept_id),
    year_level  INT CHECK (year_level BETWEEN 1 AND 4)
);

-- Insert sample departments
INSERT INTO Department (dept_name, building) VALUES
('Computer Science', 'Block A'),
('Electronics', 'Block B'),
('Mechanical', 'Block C'),
('Civil', 'Block D'),
('Mathematics', 'Block E');

-- Insert sample students
INSERT INTO Student (student_name, dept_id, year_level) VALUES
('Ananya Iyer', 1, 2),
('Rahul Verma', 2, 3),
('Sneha Kulkarni', 1, 1),
('Vikram Singh', 3, 4),
('Meera Nair', 5, 2);

-- Update: change department for a student
UPDATE Student
SET dept_id = 2
WHERE student_name = 'Sneha Kulkarni';

-- Delete: remove a student based on condition
DELETE FROM Student
WHERE student_name = 'Vikram Singh' AND year_level = 4;

/* ==========================================================
   4. Banking transaction simulation
   ========================================================== */
DROP TABLE IF EXISTS Account;
CREATE TABLE Account (
    account_id SERIAL PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO Account (account_holder, balance) VALUES
('Account A', 10000.00),
('Account B', 5000.00)
ON CONFLICT DO NOTHING; -- Safe re-run

-- Successful transfer using COMMIT
START TRANSACTION;
UPDATE Account SET balance = balance - 500 WHERE account_holder = 'Account A';
UPDATE Account SET balance = balance + 500 WHERE account_holder = 'Account B';
SELECT * FROM Account; -- Intermediate result
COMMIT;

-- Failed transfer with rollback
START TRANSACTION;
UPDATE Account SET balance = balance - 500 WHERE account_holder = 'Account A';
UPDATE Account SET balance = balance + 500 WHERE account_holder = 'Account B';
SELECT * FROM Account; -- Shows temporary changes
ROLLBACK; -- Restores balances to state after previous COMMIT
SELECT * FROM Account; -- Demonstrates rollback effect

/* ==========================================================
   5. SQL classifications and DBMS taxonomy
   ========================================================== */
-- DDL example
CREATE TABLE IF NOT EXISTS AuditLog (
    audit_id  SERIAL PRIMARY KEY,
    action    VARCHAR(50),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- DML example
INSERT INTO AuditLog (action) VALUES ('Inserted sample transaction');

-- DCL example (syntax varies; works on PostgreSQL/MySQL with privileges)
-- GRANT SELECT ON Customer TO reporting_user;

-- TCL example
START TRANSACTION;
INSERT INTO AuditLog (action) VALUES ('TCL demo row');
COMMIT;

-- DBMS Classification Note:
-- Example assumes PostgreSQL/MySQL, which are Relational DBMS because:
-- 1. They store data in normalized tables linked by primary/foreign keys.
-- 2. They enforce ACID properties through transactions and constraints.
-- 3. They use SQL as the primary data manipulation and definition language.
