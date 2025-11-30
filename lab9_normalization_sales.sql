-- Lab 9: Database Normalization - Sales Table Example #postgres
-- Sections:
-- a) Perform normalization step-by-step by identifying partial and transitive dependencies
-- b) Write SQL queries to create the final normalized tables
-- c) Insert sample data to show correctness

/*
Original Unnormalized Table:
Sales(SaleID, Date, CustomerName, CustomerCity, ProductID, ProductName, UnitPrice, Qty)

Functional Dependencies Analysis:
- SaleID → Date, CustomerName, CustomerCity
- ProductID → ProductName, UnitPrice
- CustomerName → CustomerCity (transitive dependency)
- (SaleID, ProductID) → Qty (composite primary key for 1NF/2NF)

Normalization Steps:
1NF: Remove repeating groups (already in 1NF, but we'll establish composite PK)
2NF: Remove partial dependencies (non-key attributes depend on part of composite key)
3NF: Remove transitive dependencies (non-key attributes depend on other non-key attributes)
BCNF: Verify all determinants are candidate keys
*/

-- Step 0: Unnormalized Table (with sample data showing anomalies)
DROP TABLE IF EXISTS Sales_Unnormalized;
CREATE TABLE Sales_Unnormalized (
    SaleID INT,
    Date DATE,
    CustomerName VARCHAR(100),
    CustomerCity VARCHAR(50),
    ProductID INT,
    ProductName VARCHAR(100),
    UnitPrice DECIMAL(8,2),
    Qty INT,
    -- Composite primary key to show partial dependencies
    PRIMARY KEY (SaleID, ProductID)
);

-- Sample data demonstrating anomalies
INSERT INTO Sales_Unnormalized VALUES
(1001, '2024-01-15', 'Alice Johnson', 'New York', 2001, 'Laptop', 999.99, 2),
(1001, '2024-01-15', 'Alice Johnson', 'New York', 2002, 'Mouse', 25.99, 1),
(1002, '2024-01-16', 'Bob Smith', 'Los Angeles', 2001, 'Laptop', 999.99, 1),
(1002, '2024-01-16', 'Bob Smith', 'Los Angeles', 2003, 'Keyboard', 79.99, 2),
(1003, '2024-01-17', 'Alice Johnson', 'New York', 2004, 'Monitor', 299.99, 1);

-- Anomalies demonstrated:
-- Update anomaly: Changing 'Alice Johnson' city requires updating multiple rows
-- Insertion anomaly: Cannot add customer without a sale
-- Deletion anomaly: Deleting last sale for customer removes customer info

SELECT 'Unnormalized Table - Showing Anomalies' as stage, * FROM Sales_Unnormalized;

-- Step 1: First Normal Form (1NF)
-- Already in 1NF (atomic values), but we establish composite PK clearly
DROP TABLE IF EXISTS Sales_1NF;
CREATE TABLE Sales_1NF AS SELECT * FROM Sales_Unnormalized;
ALTER TABLE Sales_1NF ADD PRIMARY KEY (SaleID, ProductID);

SELECT '1NF - Atomic values with composite primary key' as stage, * FROM Sales_1NF;

-- Step 2: Second Normal Form (2NF)
-- Remove partial dependencies:
-- SaleID determines Date, CustomerName, CustomerCity
-- ProductID determines ProductName, UnitPrice
-- (SaleID, ProductID) determines Qty

DROP TABLE IF EXISTS Sales_2NF_Sales;
DROP TABLE IF EXISTS Sales_2NF_Customers;
DROP TABLE IF EXISTS Sales_2NF_Products;
DROP TABLE IF EXISTS Sales_2NF_SaleDetails;

CREATE TABLE Sales_2NF_Sales (
    SaleID INT PRIMARY KEY,
    Date DATE NOT NULL,
    CustomerName VARCHAR(100) NOT NULL
);

CREATE TABLE Sales_2NF_Customers (
    CustomerName VARCHAR(100) PRIMARY KEY,
    CustomerCity VARCHAR(50) NOT NULL
);

CREATE TABLE Sales_2NF_Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(8,2) NOT NULL CHECK (UnitPrice > 0)
);

CREATE TABLE Sales_2NF_SaleDetails (
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Qty INT NOT NULL CHECK (Qty > 0),
    PRIMARY KEY (SaleID, ProductID),
    FOREIGN KEY (SaleID) REFERENCES Sales_2NF_Sales(SaleID),
    FOREIGN KEY (ProductID) REFERENCES Sales_2NF_Products(ProductID)
);

-- Populate 2NF tables
INSERT INTO Sales_2NF_Sales (SaleID, Date, CustomerName) VALUES
(1001, '2024-01-15', 'Alice Johnson'),
(1002, '2024-01-16', 'Bob Smith'),
(1003, '2024-01-17', 'Alice Johnson');

INSERT INTO Sales_2NF_Customers (CustomerName, CustomerCity) VALUES
('Alice Johnson', 'New York'),
('Bob Smith', 'Los Angeles');

INSERT INTO Sales_2NF_Products (ProductID, ProductName, UnitPrice) VALUES
(2001, 'Laptop', 999.99),
(2002, 'Mouse', 25.99),
(2003, 'Keyboard', 79.99),
(2004, 'Monitor', 299.99);

INSERT INTO Sales_2NF_SaleDetails (SaleID, ProductID, Qty) VALUES
(1001, 2001, 2),
(1001, 2002, 1),
(1002, 2001, 1),
(1002, 2003, 2),
(1003, 2004, 1);

SELECT '2NF - Partial dependencies removed' as stage, 'Sales_2NF_Sales' as table_name, * FROM Sales_2NF_Sales
UNION ALL
SELECT '2NF', 'Sales_2NF_Customers', * FROM Sales_2NF_Customers
UNION ALL
SELECT '2NF', 'Sales_2NF_Products', * FROM Sales_2NF_Products
UNION ALL
SELECT '2NF', 'Sales_2NF_SaleDetails', * FROM Sales_2NF_SaleDetails;

-- Step 3: Third Normal Form (3NF)
-- Remove transitive dependencies:
-- CustomerName → CustomerCity (non-key attribute depends on another non-key attribute)

DROP TABLE IF EXISTS Sales_3NF_Sales;
DROP TABLE IF EXISTS Sales_3NF_Customers;
DROP TABLE IF EXISTS Sales_3NF_Products;
DROP TABLE IF EXISTS Sales_3NF_SaleDetails;

CREATE TABLE Sales_3NF_Customers (
    CustomerID SERIAL PRIMARY KEY,
    CustomerName VARCHAR(100) UNIQUE NOT NULL,
    CustomerCity VARCHAR(50) NOT NULL
);

CREATE TABLE Sales_3NF_Sales (
    SaleID INT PRIMARY KEY,
    Date DATE NOT NULL,
    CustomerID INT NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Sales_3NF_Customers(CustomerID)
);

CREATE TABLE Sales_3NF_Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(8,2) NOT NULL CHECK (UnitPrice > 0)
);

CREATE TABLE Sales_3NF_SaleDetails (
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Qty INT NOT NULL CHECK (Qty > 0),
    PRIMARY KEY (SaleID, ProductID),
    FOREIGN KEY (SaleID) REFERENCES Sales_3NF_Sales(SaleID),
    FOREIGN KEY (ProductID) REFERENCES Sales_3NF_Products(ProductID)
);

-- Populate 3NF tables
INSERT INTO Sales_3NF_Customers (CustomerName, CustomerCity) VALUES
('Alice Johnson', 'New York'),
('Bob Smith', 'Los Angeles');

INSERT INTO Sales_3NF_Sales (SaleID, Date, CustomerID) VALUES
(1001, '2024-01-15', 1),
(1002, '2024-01-16', 2),
(1003, '2024-01-17', 1);

INSERT INTO Sales_3NF_Products (ProductID, ProductName, UnitPrice) VALUES
(2001, 'Laptop', 999.99),
(2002, 'Mouse', 25.99),
(2003, 'Keyboard', 79.99),
(2004, 'Monitor', 299.99);

INSERT INTO Sales_3NF_SaleDetails (SaleID, ProductID, Qty) VALUES
(1001, 2001, 2),
(1001, 2002, 1),
(1002, 2001, 1),
(1002, 2003, 2),
(1003, 2004, 1);

SELECT '3NF - Transitive dependencies removed' as stage, 'Sales_3NF_Customers' as table_name, * FROM Sales_3NF_Customers
UNION ALL
SELECT '3NF', 'Sales_3NF_Sales', * FROM Sales_3NF_Sales
UNION ALL
SELECT '3NF', 'Sales_3NF_Products', * FROM Sales_3NF_Products
UNION ALL
SELECT '3NF', 'Sales_3NF_SaleDetails', * FROM Sales_3NF_SaleDetails;

-- Step 4: Boyce-Codd Normal Form (BCNF) Verification
-- All tables are in BCNF as all determinants are candidate keys

/*
BCNF Analysis:
- Sales_3NF_Customers: CustomerID → CustomerName, CustomerCity (CustomerID is PK)
- Sales_3NF_Sales: SaleID → Date, CustomerID (SaleID is PK)
- Sales_3NF_Products: ProductID → ProductName, UnitPrice (ProductID is PK)
- Sales_3NF_SaleDetails: (SaleID, ProductID) → Qty (Composite PK)
All determinants are candidate keys → BCNF satisfied
*/

-- Final normalized schema (b) - Create the final normalized tables
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS SaleDetails;

CREATE TABLE Customers (
    CustomerID SERIAL PRIMARY KEY,
    CustomerName VARCHAR(100) UNIQUE NOT NULL,
    CustomerCity VARCHAR(50) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(8,2) NOT NULL CHECK (UnitPrice > 0),
    StockQty INT DEFAULT 0 CHECK (StockQty >= 0)
);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    SaleDate DATE NOT NULL,
    CustomerID INT NOT NULL,
    TotalAmount DECIMAL(10,2) GENERATED ALWAYS AS (
        (SELECT COALESCE SUM(sd.Qty * p.UnitPrice) FROM SaleDetails sd JOIN Products p ON sd.ProductID = p.ProductID WHERE sd.SaleID = Sales.SaleID)
    ) STORED,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE SaleDetails (
    SaleID INT NOT NULL,
    ProductID INT NOT NULL,
    Qty INT NOT NULL CHECK (Qty > 0),
    LineTotal DECIMAL(10,2) GENERATED ALWAYS AS (Qty * (SELECT UnitPrice FROM Products WHERE ProductID = SaleDetails.ProductID)) STORED,
    PRIMARY KEY (SaleID, ProductID),
    FOREIGN KEY (SaleID) REFERENCES Sales(SaleID) ON DELETE CASCADE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- (c) Insert sample data to show correctness
INSERT INTO Customers (CustomerName, CustomerCity) VALUES
('Alice Johnson', 'New York'),
('Bob Smith', 'Los Angeles'),
('Carol Davis', 'Chicago');

INSERT INTO Products (ProductID, ProductName, UnitPrice, StockQty) VALUES
(2001, 'Laptop', 999.99, 50),
(2002, 'Mouse', 25.99, 200),
(2003, 'Keyboard', 79.99, 150),
(2004, 'Monitor', 299.99, 75),
(2005, 'Webcam', 49.99, 100);

INSERT INTO Sales (SaleID, SaleDate, CustomerID) VALUES
(1001, '2024-01-15', 1),
(1002, '2024-01-16', 2),
(1003, '2024-01-17', 1),
(1004, '2024-01-18', 3);

INSERT INTO SaleDetails (SaleID, ProductID, Qty) VALUES
(1001, 2001, 2),
(1001, 2002, 1),
(1002, 2001, 1),
(1002, 2003, 2),
(1003, 2004, 1),
(1004, 2005, 3);

-- Queries to demonstrate the benefits of normalization
-- Show complete sales information (joins demonstrate data integrity)
SELECT s.SaleID,
       s.SaleDate,
       c.CustomerName,
       c.CustomerCity,
       p.ProductName,
       sd.Qty,
       p.UnitPrice,
       sd.LineTotal,
       s.TotalAmount
FROM Sales s
JOIN Customers c ON s.CustomerID = c.CustomerID
JOIN SaleDetails sd ON s.SaleID = sd.SaleID
JOIN Products p ON sd.ProductID = p.ProductID
ORDER BY s.SaleID, p.ProductName;

-- Demonstrate anomaly resolution
-- Update anomaly resolved: Update customer city in one place
UPDATE Customers SET CustomerCity = 'New York City' WHERE CustomerName = 'Alice Johnson';

-- Insertion anomaly resolved: Add customer without sale
INSERT INTO Customers (CustomerName, CustomerCity) VALUES ('David Wilson', 'Boston');

-- Deletion anomaly resolved: Delete sale without losing customer/product info
DELETE FROM SaleDetails WHERE SaleID = 1004 AND ProductID = 2005;

-- Final verification showing normalized structure
SELECT 'Final Normalized Schema Summary' as info,
       'Customers' as table_name, 
       COUNT(*) as record_count 
FROM Customers
UNION ALL
SELECT 'Final Normalized Schema Summary', 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Final Normalized Schema Summary', 'Sales', COUNT(*) FROM Sales
UNION ALL
SELECT 'Final Normalized Schema Summary', 'SaleDetails', COUNT(*) FROM SaleDetails;
