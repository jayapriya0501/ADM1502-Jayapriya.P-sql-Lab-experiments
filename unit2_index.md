# DBMS Lab Experiments - Unit 2: Database Design, ER-Diagram and UML

This directory contains five comprehensive SQL labs covering database design concepts, ER modeling, UML mapping, normalization, and Codd's rules. Each lab includes sample data and verification queries.

## Learning Outcomes Mapping

| Lab | File | Course Outcome | Bloom's Level | Focus Area |
|-----|------|----------------|---------------|------------|
| 6 | `lab6_hospital_er_model.sql` | CO1 | Understand (U) | ER Model Design |
| 7 | `lab7_library_er_to_relational.sql` | CO2 | Apply (A) | ER-to-Relational Transformation |
| 8 | `lab8_uml_employee_department.sql` | CO3 | Apply (A) | UML to Database Mapping |
| 9 | `lab9_normalization_sales.sql` | CO4 | Analyze (An) | Database Normalization |
| 10 | `lab10_codds_rules.sql` | CO5 | Evaluate (E) | Codd's Rules & Integrity |

## Lab Details

### Lab 6: Hospital Management System - ER Model Design
**Topics:** Entity identification, primary/composite keys, weak entities, participation constraints, cardinality
- Entities: Doctor, Patient, Department, Appointment, Medicine, Prescription
- Weak entities: Appointment, Prescription (composite keys)
- Relationships: Doctor-Patient (M:N), Patient-Appointment (1:N)

### Lab 7: Library System - ER to Relational Conversion
**Topics:** Entity integrity, referential integrity, weak entity representation
- Tables: Book, Member, Author, Borrow (weak entity)
- M:N relationships via junction tables
- Comprehensive constraint enforcement

### Lab 8: UML Class Diagram to Database Mapping
**Topics:** Class-to-table mapping, association implementation, foreign key constraints
- Classes: Employee, Department
- Association: N:1 (Employees to Departments)
- Total participation enforcement

### Lab 9: Database Normalization - Sales Example
**Topics:** 1NF, 2NF, 3NF, BCNF, functional dependencies, anomaly resolution
- Original: `Sales(SaleID, Date, CustomerName, CustomerCity, ProductID, ProductName, UnitPrice, Qty)`
- Step-by-step transformation with sample data at each stage
- Before/after anomaly demonstrations

### Lab 10: Codd's Rules and Integrity Constraints
**Topics:** Entity integrity, referential integrity, domain integrity, Codd's rules
- Demonstrates Rules 1, 3, 6, 7, 10 with practical examples
- PK/FK/CHECK/NOT NULL constraints
- Integrity independence through catalog constraints

## How to Run These Labs

### Option 1: Online SQL Sandboxes (Recommended)
1. **DB Fiddle** (https://db-fiddle.com)
   - Select PostgreSQL (most files use #postgres syntax)
   - Copy entire lab file content
   - Click "Build Schema" then "Run SQL"

2. **SQL Fiddle** (http://sqlfiddle.com)
   - Choose PostgreSQL 9.6 or MySQL 5.6 (check file header)
   - Paste schema in left panel, queries in right panel

### Option 2: Local Database Setup
If you have local PostgreSQL/MySQL installed:
```bash
# PostgreSQL
psql -U <username> -d <database> -f lab6_hospital_er_model.sql

# MySQL
mysql -u <username> -p <database> < lab6_hospital_er_model.sql
```

### Execution Tips
- Each lab is self-contained with `DROP TABLE IF EXISTS` statements
- Run labs sequentially to observe different design approaches
- Sample data demonstrates all concepts and constraints
- Verification queries at the end of each lab show results

## Key Concepts Demonstrated

### ER Modeling
- Entity identification and attribute specification
- Relationship cardinality and participation constraints
- Weak entity representation with composite keys
- M:N relationship implementation via junction tables

### UML Mapping
- Class-to-table transformation
- Association implementation through foreign keys
- Multiplicity constraints in SQL
- Total vs. partial participation

### Normalization
- Functional dependency analysis
- Anomaly identification and resolution
- Progressive normalization (1NF → 2NF → 3NF → BCNF)
- Sample data showing before/after states

### Database Integrity
- Entity integrity (PRIMARY KEY constraints)
- Referential integrity (FOREIGN KEY constraints)
- Domain integrity (CHECK, NOT NULL, UNIQUE constraints)
- Codd's rules practical implementation

## Academic Notes

These labs align with standard DBMS curriculum requirements:
- **CO1 (Understand):** Basic database design and ER modeling concepts
- **CO2 (Apply):** Transforming ER diagrams to relational schemas
- **CO3 (Apply):** Mapping UML class diagrams to database structures
- **CO4 (Analyze):** Normalization analysis and dependency identification
- **CO5 (Evaluate):** Database quality assessment using Codd's rules

Each lab includes comprehensive comments explaining theoretical concepts alongside practical SQL implementation, making them suitable for both learning and assessment purposes.
