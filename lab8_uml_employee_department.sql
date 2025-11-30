-- Lab 8: UML Class Diagram to Database Mapping #postgres
-- Sections:
-- a) Write SQL CREATE TABLE statements for both classes
-- b) Implement the association using foreign key constraints

/*
UML Class Diagram Design:

Class: Employee
Attributes:
- EmpID (Primary Key)
- Name (String)
- Salary (Decimal)

Class: Department
Attributes:
- DeptID (Primary Key)
- DeptName (String)

Association: Each employee belongs to one department
- Cardinality: Many Employees to One Department (N:1)
- Participation: Total on Employee side (every employee must belong to a department)
- Implementation: Foreign key in Employee table referencing Department
*/

-- a) Write SQL CREATE TABLE statements for both classes
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Department;

-- Create Department table first (referenced by Employee)
CREATE TABLE Department (
    DeptID SERIAL PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100),
    Budget DECIMAL(12,2) CHECK (Budget >= 0),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Employee table with association to Department
CREATE TABLE Employee (
    EmpID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary > 0),
    HireDate DATE DEFAULT CURRENT_DATE,
    Email VARCHAR(100) UNIQUE,
    
    -- b) Implement the association using foreign key constraints
    DeptID INT NOT NULL,
    CONSTRAINT fk_employee_department
        FOREIGN KEY (DeptID) 
        REFERENCES Department(DeptID)
        ON DELETE RESTRICT -- Prevent deletion of department if employees exist
        ON UPDATE CASCADE -- Update DeptID in employees if department DeptID changes
);

-- Add additional constraints for business rules
ALTER TABLE Employee 
ADD CONSTRAINT chk_employee_hire_date 
CHECK (HireDate <= CURRENT_DATE);

-- Create indexes for performance
CREATE INDEX idx_employee_name ON Employee(Name);
CREATE INDEX idx_employee_salary ON Employee(Salary);
CREATE INDEX idx_department_name ON Department(DeptName);

-- Sample data to demonstrate the UML mapping
INSERT INTO Department (DeptName, Location, Budget) VALUES
('Engineering', 'Building A', 500000.00),
('Marketing', 'Building B', 200000.00),
('Human Resources', 'Building C', 150000.00),
('Finance', 'Building D', 300000.00),
('Sales', 'Building E', 250000.00);

INSERT INTO Employee (Name, Salary, HireDate, Email, DeptID) VALUES
('John Smith', 75000.00, '2020-01-15', 'john.smith@company.com', 1),
('Sarah Johnson', 65000.00, '2020-03-20', 'sarah.johnson@company.com', 1),
('Mike Davis', 55000.00, '2021-02-10', 'mike.davis@company.com', 2),
('Emily Wilson', 60000.00, '2021-06-15', 'emily.wilson@company.com', 3),
('Robert Brown', 70000.00, '2019-11-05', 'robert.brown@company.com', 4),
('Lisa Anderson', 52000.00, '2022-01-20', 'lisa.anderson@company.com', 2),
('David Martinez', 58000.00, '2022-04-12', 'david.martinez@company.com', 5),
('Jennifer Taylor', 72000.00, '2019-09-18', 'jennifer.taylor@company.com', 4);

-- Queries to verify the UML mapping and association

-- Show all departments with employee counts
SELECT d.DeptID,
       d.DeptName,
       d.Location,
       COUNT(e.EmpID) as EmployeeCount,
       AVG(e.Salary) as AverageSalary
FROM Department d
LEFT JOIN Employee e ON d.DeptID = e.DeptID
GROUP BY d.DeptID, d.DeptName, d.Location
ORDER BY d.DeptName;

-- Show employees with their department information (demonstrating association)
SELECT e.EmpID,
       e.Name as EmployeeName,
       e.Salary,
       e.HireDate,
       d.DeptName as Department,
       d.Location as DepartmentLocation
FROM Employee e
JOIN Department d ON e.DeptID = d.DeptID
ORDER BY d.DeptName, e.Name;

-- Demonstrate the N:1 relationship (many employees to one department)
SELECT 'Engineering Department' as Department,
       STRING_AGG(e.Name, ', ' ORDER BY e.Name) as Employees
FROM Employee e
JOIN Department d ON e.DeptID = d.DeptID
WHERE d.DeptName = 'Engineering'

UNION ALL

SELECT 'Marketing Department' as Department,
       STRING_AGG(e.Name, ', ' ORDER BY e.Name) as Employees
FROM Employee e
JOIN Department d ON e.DeptID = d.DeptID
WHERE d.DeptName = 'Marketing'

UNION ALL

SELECT 'Human Resources Department' as Department,
       STRING_AGG(e.Name, ', ' ORDER BY e.Name) as Employees
FROM Employee e
JOIN Department d ON e.DeptID = d.DeptID
WHERE d.DeptName = 'Human Resources';

-- Test referential integrity (uncomment to test - these would fail)
-- INSERT INTO Employee (Name, Salary, HireDate, Email, DeptID) 
-- VALUES ('Test Employee', 50000, '2023-01-01', 'test@company.com', 999); -- Invalid DeptID
-- DELETE FROM Department WHERE DeptID = 1; -- Would fail due to existing employees

-- Demonstrate total participation (all employees must have a department)
SELECT 'All employees have departments (total participation)' as Validation,
       CASE 
           WHEN COUNT(*) = COUNT(DeptID) THEN 'Valid'
           ELSE 'Invalid - some employees lack departments'
       END as Result
FROM Employee;

-- Show department statistics
SELECT d.DeptName,
       d.Budget as DepartmentBudget,
       COUNT(e.EmpID) as NumberOfEmployees,
       SUM(e.Salary) as TotalSalaryExpense,
       d.Budget - SUM(e.Salary) as RemainingBudget
FROM Department d
LEFT JOIN Employee e ON d.DeptID = e.DeptID
GROUP BY d.DeptID, d.DeptName, d.Budget
ORDER BY d.DeptName;
