# DBMS Lab Experiments – Unit 1

This repo contains a single SQL script (`unit1_lab.sql`) that implements every query requested in the Unit 1 lab brief: entity creation, DBMS architecture layers, student management CRUD, banking transactions with COMMIT/ROLLBACK, and SQL classification examples.

## Prerequisites
- Any relational DBMS that supports standard SQL (PostgreSQL recommended; MySQL works with minimal changes).
- Access to a SQL client such as `psql`, `mysql`, DBeaver, or pgAdmin.

## How to Run
1. Launch your SQL client and connect to the target database/schema where you want to run the lab.
2. Execute the script in order:
   - **CLI example (PostgreSQL):**
     ```bash
     psql -U <username> -d <database> -f unit1_lab.sql
     ```
   - **CLI example (MySQL):**
     ```bash
     mysql -u <username> -p <database> < unit1_lab.sql
     ```
3. Alternatively, open the file in a GUI tool and run the sections one-by-one to observe intermediate outputs (recommended for teaching/demonstration).

## Script Structure Overview
1. **Online Shopping schema** – Creates `Customer`, `Product`, and `Orders`, sets PK/FK constraints, and lists customers with orders.
2. **DBMS architecture demo** – Builds a view (`CustomerView`), a conceptual table (`Book`), and an internal-schema-focused table (`StorageOptionsDemo`).
3. **Student Management System** – Creates `Department` and `Student`, inserts five rows each, performs update and delete operations.
4. **Banking transaction** – Shows ACID behavior via `START TRANSACTION`, `COMMIT`, and `ROLLBACK` during a ₹500 transfer between accounts.
5. **SQL classifications** – Provides DDL, DML, DCL, TCL examples plus relational DBMS justification notes.

> Re-run the script at any time: it starts each section with `DROP TABLE IF EXISTS` to keep the environment clean for repeat executions.
