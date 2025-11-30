-- Lab 10: Codd's Rules and Integrity Constraints #postgres
-- Sections:
-- a) Enforce entity integrity and referential integrity using PK and FK
-- b) Demonstrate domain integrity using CHECK and NOT NULL constraints
-- c) Explain how these constraints satisfy specific Codd's rules ( choose any 3 rules)

/*
Codd's 12 Rules for Relational Database Management Systems:
This lab demonstrates how PostgreSQL/MySQL implement key Codd's rules through constraints.

Rules demonstrated in this lab:
1. Rule 1: The Information Rule - All data is represented in tables
2. Rule 3: Systematic Treatment of Null Values - NULL values are handled uniformly
3. Rule 5: Comprehensive Data Sublanguage Rule - SQL as comprehensive language
4. Rule 6: The View Updating Rule - Views are updatable ( database systems for theoretical purposes)
5. Rule 7: High-Level Insert, Update, and Delete - Data manipulation operations
6. Rule 10: Integrity Independence - Integrity constraints specified in relational language
*/

-- Create tables to demonstrate Codd's rules with integrity constraints
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Orders;

-- a) Enforce entity integrity and referential integrity using PK and FK
CREATE TABLE Customers (
    CustomerID SERIAL PRIMARY KEY, -- Entity integrity: unique identifier
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(20),
    Address VARCHAR(200),
    RegistrationDate DATE DEFAULT CURRENT_DATE,
    
    -- Domain integrity constraints
    CONSTRAINT chk_email_format CHECK (Email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_phone_format CHECK (Phone ~ '^\d{10,15}$' OR Phone IS NULL)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY, -- Entity integrity
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    UnitPrice DECIMAL(10,2) NOT NULL,
    StockQuantity INT DEFAULT 0,
    
    -- Domain integrity constraints
    CONSTRAINT chk_price_positive CHECK (UnitPrice > 0),
    CONSTRAINT chk_stock_non_negative CHECK (StockQuantity >= 0),
    CONSTRAINT chk_category_valid CHECK (Category IN ('Electronics', 'Clothing', 'Books', 'Home', 'Sports'))
);

CREATE TABLE Orders (
    OrderID SERIAL PRIMARY KEY, -- Entity integrity
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT CURRENT_DATE,
    ShippingAddress VARCHAR(200),
    TotalAmount DECIMAL(12,2) NOT NULL,
    
    -- Referential integrity: CustomerID must exist in Customers table
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID)
        ON DELETE RESTRICT -- Prevent deletion of customer with orders
        ON UPDATE CASCADE, -- Update CustomerID if Customer.CustomerID changes
        
    -- Domain integrity
    CONSTRAINT chk_total_amount_positive CHECK (TotalAmount >= 0),
    CONSTRAINT chk_order_date_not_future CHECK (OrderDate <= CURRENT_DATE)
);

CREATE TABLE OrderItems (
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    LineTotal DECIMAL(12,2) GENERATED ALWAYS AS (Quantity * UnitPrice) STORED,
    
    -- Composite primary key and referential integrity
    PRIMARY KEY (OrderID, ProductID),
    CONSTRAINT fk_orderitems_order
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
        ON DELETE CASCADE,
    CONSTRAINT fk_orderitems_product
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
        ON DELETE RESTRICT,
        
    -- Domain integrity
    CONSTRAINT chk_quantity_positive CHECK (Quantity > 0),
    CONSTRAINT chk_unitprice_positive CHECK (UnitPrice > 0)
);

-- b) Demonstrate domain integrity using CHECK and NOT NULL constraints
-- Additional domain integrity examples
CREATE TABLE Employees (
    EmployeeID SERIAL PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Salary DECIMAL(10,2) NOT NULL,
    Department VARCHAR(50),
    HireDate DATE NOT NULL,
    
    -- Domain integrity with complex constraints
    CONSTRAINT chk_salary_range CHECK (Salary BETWEEN 20000 AND 500000),
    CONSTRAINT chk_department_valid CHECK (Department IN ('IT', 'HR', 'Sales', 'Marketing', 'Finance')),
    CONSTRAINT chk_hire_date_reasonable CHECK (HireDate BETWEEN '1990-01-01' AND CURRENT_DATE),
    CONSTRAINT chk_email_format CHECK (Email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Insert sample data to demonstrate integrity constraints
INSERT INTO Customers (CustomerName, Email, Phone, Address) VALUES
('Alice Johnson', 'alice.johnson@email.com', '5551234567', '123 Main St, New York, NY'),
('Bob Smith', 'bob.smith@email.com', '5559876543', '456 Oak Ave, Los Angeles, CA'),
('Carol Davis', 'carol.davis@email.com', '5554567890', '789 Pine Rd, Chicago, IL'),
('David Wilson', 'david.wilson@email.com', NULL, '321 Elm St, Boston, MA'); -- NULL phone allowed

INSERT INTO Products (ProductID, ProductName, Category, UnitPrice, StockQuantity) VALUES
(1001, 'Laptop Pro', 'Electronics', 999.99, 50),
(1002, 'Wireless Mouse', 'Electronics', 29.99, 200),
(1003, 'Business Shirt', 'Clothing', 49.99, 100),
(1004, 'SQL Guide', 'Books', 39.99, 75),
(1005, 'Yoga Mat', 'Sports', 24.99, 150);

INSERT INTO Orders (CustomerID, ShippingAddress, TotalAmount) VALUES
(1, '123 Main St, New York, NY', 1029.98),
(2, '456 Oak Ave, Los Angeles, CA', 79.98),
(1, '123 Main St, New York, NY', 39.99),
(3, '789 Pine Rd, Chicago, IL', 124.97);

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1001, 1, 999.99), -- Laptop
(1, 1002, 1, 29.99),  -- Mouse
(2, 1003, 1, 49.99),  -- Shirt
(2, 1002, 1, 29.99),  -- Mouse
(3, 1004, 1, 39.99),  -- Book
(4, 1005, 5, 24.99);  -- 5 yoga mats

INSERT INTO Employees (FirstName, LastName, Email, Salary, Department, HireDate) VALUES
('John', 'Anderson', 'john.anderson@company.com', 75000.00, 'IT', '2020-01-15'),
('Sarah', 'Mitchell', 'sarah.mitchell@company.com', 65000.00, 'HR', '2021-03-20'),
('Mike', 'Thompson', 'mike.thompson@company.com', 80000.00, 'Sales', '2019-11-10'),
('Emily', 'Rodriguez', 'emily.rodrriguez@company.com', 70000.00, 'Marketing', '2022-02-15');

-- c) Explain how these constraints satisfy specific Codd's rules

/*
Codd's Rule 1: The Information Rule
"All information in a relational database is represented explicitly at the logical level and in exactly one way - by values in tables."

Demonstration:
- All data (customers, products, orders, employees) is stored in tables
- No hidden data or pointers - everything is accessible through SQL
- Relationships are represented by foreign key values in tables, not by physical links
*/

-- Query demonstrating Rule 1: All information accessible through tables
SELECT 'Rule 1 - Information Rule: All data in tables' as demonstration,
       c.CustomerName, o.OrderDate, p.ProductName, oi.Quantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderItems oi ON o.OrderID = oi.OrderID
JOIN Products p ON oi.ProductID = p.ProductID
ORDER BY o.OrderDate;

/*
Codd's Rule 3: Systematic Treatment of Null Values
"Null values ( distinct from zero or any blank character and distinct for all data types) are supported for representing missing information and inapplicable information in a systematic way, independent of data type."

Demonstration:
- Phone field allows NULL to represent missing information
- NULL is handled consistently across all data types
- NULL values are ignored in aggregate functions and comparisons
*/

-- Query demonstrating Rule 3: Systematic NULL treatment
SELECT 'Rule 3 - Null Values: Systematic treatment' as demonstration,
       CustomerName,
       CASE 
           WHEN Phone IS NULL THEN 'No phone provided'
           ELSE Phone
       END as PhoneStatus
FROM Customers;

/*
Codd's Rule 6: The View Updating Rule
"All views that are theoretically updatable are also updatable by the system."

Demonstration:
- Views can be created and updated ( underlying tables are maintained
- Views provide logical data independence
- Changes through views propagate to base tables
*/

-- Create an updatable view to demonstrate Rule 6
CREATE OR REPLACE VIEW CustomerOrderSummary AS
SELECT c.CustomerID,
       c.CustomerName,
       c.Email,
       COUNT(o.OrderID) as OrderCount,
       COALESCE(SUM(o.TotalAmount), 0) as TotalSpent
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName, c.Email;

-- View update demonstration ( the underlying customer table would be updated
-- Note: This is a simple view; complex views may not be updatable
SELECT 'Rule 6 - View Updating: Views provide data independence' as demonstration, * FROM CustomerOrderSummary;

/*
Codd's Rule 10: Integrity Independence
"Integrity constraints specific to a particular relational database must be definable in the relational data sublanguage and storable in the catalog, not in the application programs."

Demonstration:
- All integrity constraints ( PRIMARY KEY, FOREIGN KEY, CHECK, NOT NULL) are defined in SQL
- Constraints are stored in the database catalog ( system tables
- Applications don't need to enforce data integrity rules
*/

-- Query to show constraints from catalog ( demonstrating Rule 10
SELECT 'Rule 10 - Integrity Independence: Constraints in database' as demonstration,
       table_name,
       constraint_name,
       constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'public' 
  AND table_name IN ('Customers', 'Products', 'Orders', 'OrderItems', 'Employees')
ORDER BY table_name, constraint_name;

/*
Codd's Rule 7: High-Level Insert, Update, and Delete
"The capability of handling a base relation or a derived relation as a single operand applies not only to the retrieval of data but also to the insertion, update, and deletion of data."

Demonstration:
- High-level operations work on entire tables or result sets
- Set-based operations are supported
- Complex data manipulation through SQL
*/

-- Demonstrate Rule 7: High-level operations
-- Update all product prices in a category
UPDATE Products SET UnitPrice = UnitPrice * 1.10 WHERE Category = 'Electronics';

-- Delete all orders older than a specific date
-- DELETE FROM Orders WHERE OrderDate < '2024-01-01';

-- Insert multiple records in single statement
INSERT INTO Customers (CustomerName, Email, Phone, Address) VALUES
('Test Customer 1', 'test1@email.com', '5551111111', '111 Test St'),
('Test Customer 2', 'test2@email.com', '5552222222', '222 Test Ave');

SELECT 'Rule 7 - High-Level Operations: Set-based manipulation' as demonstration,
       'Updated electronics prices by 10%' as operation_result;

-- Final verification of all integrity constraints working together
SELECT 'Codd''s Rules Demonstration Complete' as status,
       'All integrity constraints enforced through SQL' as achievement,
       COUNT(*) as total_customers,
       (SELECT COUNT(*) FROM Products) as total_products,
       (SELECT COUNT(*) FROM Orders) as total_orders,
       (SELECT COUNT(*) FROM Employees) as total_employees
FROM Customers;

-- Test constraint violations (uncomment to test - these would fail)
-- INSERT INTO Customers (CustomerName, Email, Phone, Address) 
-- VALUES ('Invalid Email', 'invalid-email', '5551234567', '123 St'); -- Invalid email format
-- INSERT INTO Products (ProductID, ProductName, Category, UnitPrice, StockQuantity) 
-- VALUES (1006, 'Invalid Product', 'InvalidCategory', -10, -5); -- Negative price and stock
-- INSERT INTO Orders (CustomerID, ShippingAddress, TotalAmount) 
-- VALUES (999, '123 St', 100); -- Invalid CustomerID
