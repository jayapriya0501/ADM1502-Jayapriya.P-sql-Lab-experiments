-- Lab 3: Student Management System #postgres
-- Sections:
-- a) Create tables Student and Department
-- b) Insert at least five records into both tables
-- c) Update the department of a student
-- d) Delete a student record based on a condition

-- a) Create tables Student and Department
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

-- b) Insert at least five records into both tables
INSERT INTO Department (dept_name, building) VALUES
('Computer Science', 'Block A'),
('Electronics', 'Block B'),
('Mechanical', 'Block C'),
('Civil', 'Block D'),
('Mathematics', 'Block E');

INSERT INTO Student (student_name, dept_id, year_level) VALUES
('Ananya Iyer', 1, 2),
('Rahul Verma', 2, 3),
('Sneha Kulkarni', 1, 1),
('Vikram Singh', 3, 4),
('Meera Nair', 5, 2);

-- c) Update the department of a student
UPDATE Student
SET dept_id = 2
WHERE student_name = 'Sneha Kulkarni';

-- d) Delete a student record based on a condition
DELETE FROM Student
WHERE student_name = 'Vikram Singh' AND year_level = 4;

-- Display results to verify operations
SELECT * FROM Department;
SELECT * FROM Student;
