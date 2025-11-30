-- Lab 2: DBMS Architecture Concepts #postgres
-- Sections:
-- a) Create a view named CustomerView showing only customer name and city (External Schema)
-- b) Create a conceptual-level table Book with appropriate attributes
-- c) Explain how the internal schema handles storage using SQL CREATE TABLE options

-- First create a Customer table to support the view (from Lab 1)
DROP TABLE IF EXISTS Customer;
CREATE TABLE Customer (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    city          VARCHAR(50) NOT NULL,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- a) Create a view named CustomerView showing only customer name and city (External Schema)
CREATE OR REPLACE VIEW CustomerView AS
SELECT first_name || ' ' || last_name AS full_name,
       city
FROM Customer;

-- b) Create a conceptual-level table Book with appropriate attributes
DROP TABLE IF EXISTS Book;
CREATE TABLE Book (
    book_id      SERIAL PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    author       VARCHAR(100) NOT NULL,
    isbn         VARCHAR(13) UNIQUE,
    published_on DATE,
    price        DECIMAL(8,2) CHECK (price >= 0)
);

-- c) Explain how the internal schema handles storage using SQL CREATE TABLE options
-- Example table with explicit physical considerations (data types, constraints, defaults)
DROP TABLE IF EXISTS StorageOptionsDemo;
CREATE TABLE StorageOptionsDemo (
    row_id        SERIAL PRIMARY KEY,
    payload       TEXT,
    flags         BIT(4) DEFAULT B'0000',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_flags_nonnull CHECK (flags IS NOT NULL)
);

-- Internal schema explanation:
-- - Data types (TEXT, BIT, TIMESTAMP) determine physical storage allocation
-- - DEFAULT values reduce storage needs for repetitive data
-- - CHECK constraints enforce data integrity at storage level
-- - SERIAL creates an auto-incrementing integer sequence for efficient indexing
