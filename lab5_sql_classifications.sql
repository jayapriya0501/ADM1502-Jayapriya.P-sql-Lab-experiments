-- Lab 5: SQL Classifications and DBMS Taxonomy #postgres
-- Sections:
-- a) Demonstrate one example each of DDL, DML, DCL, and TCL using SQL queries
-- b) Classify your DBMS as Relational, Hierarchical, Network, or NoSQL and justify

-- a) DDL (Data Definition Language) example
CREATE TABLE IF NOT EXISTS AuditLog (
    audit_id  SERIAL PRIMARY KEY,
    action    VARCHAR(50),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- a) DML (Data Manipulation Language) example
INSERT INTO AuditLog (action) VALUES ('Inserted sample transaction');

-- a) DCL (Data Control Language) example
-- Note: Uncomment and adjust for your specific DBMS and user setup
-- GRANT SELECT ON Customer TO reporting_user;

-- a) TCL (Transaction Control Language) example
START TRANSACTION;
INSERT INTO AuditLog (action) VALUES ('TCL demo row');
COMMIT;

-- Display DML results
SELECT * FROM AuditLog;

-- b) DBMS Classification
/*
Classifying PostgreSQL/MySQL as Relational DBMS:

1. Data Structure: Stores data in normalized tables (relations) with rows and columns,
   linked through primary keys and foreign keys, following the relational model.

2. ACID Properties: Enforces Atomicity, Consistency, Isolation, and Durability through
   transaction management and constraints, ensuring data integrity.

3. SQL Interface: Uses SQL (Structured Query Language) as the primary language for
   data definition, manipulation, and control, which is the standard for relational databases.

These characteristics distinguish relational DBMS from hierarchical (tree structure),
network (graph structure), and NoSQL (non-relational, often schema-less) systems.
*/
