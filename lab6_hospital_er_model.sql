-- Lab 6: Hospital Management System - ER Model Design #postgres
-- Sections:
-- a) Identify and list entities with their attributes
-- b) Specify the primary keys, composite keys, and weak entities (if any)
-- c) Define participation and cardinality constraints for Doctor-Patient and Patient-Appointment relationships

/*
ER Model Documentation (conceptual design):

Entities and Attributes:
- Doctor (DoctorID PK, FirstName, LastName, Specialization, Phone, Email)
- Patient (PatientID PK, FirstName, LastName, DOB, Gender, Address, Phone)
- Department (DeptID PK, DeptName, Location)
- Appointment (AppointmentID PK, AppointmentDate, Time, Status)
- Medicine (MedicineID PK, MedicineName, Manufacturer, Price)
- Prescription (PrescriptionID PK, Dosage, Instructions)

Relationships and Cardinalities:
- Doctor belongs_to Department (N:1) - Total participation on Doctor side
- Doctor treats Patient (M:N) - Partial participation on both sides
- Patient books Appointment (1:N) - Total participation on Appointment side
- Doctor has Appointment (1:N) - Total participation on Appointment side
- Patient receives Prescription (1:N) - Total participation on Prescription side
- Doctor prescribes Prescription (1:N) - Total participation on Prescription side

Weak Entities:
- Prescription (weak entity) - depends on both Doctor and Patient
- Appointment (weak entity) - depends on both Doctor and Patient
*/

-- a) Create entities with their attributes
DROP TABLE IF EXISTS Prescription;
DROP TABLE IF EXISTS Appointment;
DROP TABLE IF EXISTS Medicine;
DROP TABLE IF EXISTS Patient;
DROP TABLE IF EXISTS Doctor;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    DeptID SERIAL PRIMARY KEY,
    DeptName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100)
);

CREATE TABLE Doctor (
    DoctorID SERIAL PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Specialization VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(100) UNIQUE,
    DeptID INT NOT NULL,
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Patient (
    PatientID SERIAL PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DOB DATE NOT NULL,
    Gender VARCHAR(10) CHECK (Gender IN ('Male', 'Female', 'Other')),
    Address VARCHAR(200),
    Phone VARCHAR(20)
);

CREATE TABLE Medicine (
    MedicineID SERIAL PRIMARY KEY,
    MedicineName VARCHAR(100) NOT NULL,
    Manufacturer VARCHAR(100),
    Price DECIMAL(8,2) CHECK (Price > 0)
);

-- b) Weak entities with composite keys and relationships
CREATE TABLE Appointment (
    AppointmentID SERIAL,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATE NOT NULL,
    AppointmentTime TIME NOT NULL,
    Status VARCHAR(20) DEFAULT 'Scheduled' CHECK (Status IN ('Scheduled', 'Completed', 'Cancelled')),
    -- Composite primary key for weak entity
    PRIMARY KEY (AppointmentID, PatientID, DoctorID),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
        ON DELETE CASCADE,
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
        ON DELETE CASCADE
);

CREATE TABLE Prescription (
    PrescriptionID SERIAL,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    MedicineID INT NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Instructions TEXT,
    PrescriptionDate DATE DEFAULT CURRENT_DATE,
    -- Composite primary key for weak entity
    PRIMARY KEY (PrescriptionID, PatientID, DoctorID),
    CONSTRAINT fk_prescription_patient
        FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
        ON DELETE CASCADE,
    CONSTRAINT fk_prescription_doctor
        FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
        ON DELETE CASCADE,
    CONSTRAINT fk_prescription_medicine
        FOREIGN KEY (MedicineID) REFERENCES Medicine(MedicineID)
);

-- c) Participation and cardinality constraints demonstrated through table structure
/*
Doctor-Patient Relationship (M:N):
- Implemented through Prescription junction table
- Partial participation: Both Doctor and Patient can exist independently
- Cardinality: One doctor can prescribe to many patients; one patient can receive prescriptions from many doctors

Patient-Appointment Relationship (1:N):
- Patient can have multiple appointments (1:N)
- Total participation on Appointment side: Appointment must belong to a Patient
- Cardinality: One patient can book many appointments; each appointment belongs to exactly one patient
*/

-- Sample data to demonstrate the relationships
INSERT INTO Department (DeptName, Location) VALUES
('Cardiology', 'Floor 3'),
('Neurology', 'Floor 4'),
('Pediatrics', 'Floor 2');

INSERT INTO Doctor (FirstName, LastName, Specialization, Phone, Email, DeptID) VALUES
('John', 'Smith', 'Cardiologist', '555-0101', 'john.smith@hospital.com', 1),
('Sarah', 'Johnson', 'Neurologist', '555-0102', 'sarah.johnson@hospital.com', 2),
('Emily', 'Brown', 'Pediatrician', '555-0103', 'emily.brown@hospital.com', 3);

INSERT INTO Patient (FirstName, LastName, DOB, Gender, Address, Phone) VALUES
('Alice', 'Williams', '1985-03-15', 'Female', '123 Main St', '555-0201'),
('Bob', 'Davis', '1990-07-22', 'Male', '456 Oak Ave', '555-0202'),
('Charlie', 'Miller', '2005-11-08', 'Male', '789 Pine Rd', '555-0203');

INSERT INTO Medicine (MedicineName, Manufacturer, Price) VALUES
('Aspirin', 'PharmaCorp', 5.99),
('Amoxicillin', 'MediTech', 12.50),
('Ibuprofen', 'HealthPlus', 8.75);

-- Demonstrate relationships with sample data
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime, Status) VALUES
(1, 1, 1, '2024-01-15', '10:00:00', 'Scheduled'),
(2, 2, 2, '2024-01-16', '14:30:00', 'Completed'),
(3, 1, 3, '2024-01-17', '11:15:00', 'Scheduled');

INSERT INTO Prescription (PrescriptionID, PatientID, DoctorID, MedicineID, Dosage, Instructions) VALUES
(1, 1, 1, 1, '500mg twice daily', 'Take after meals'),
(2, 2, 2, 2, '250mg three times daily', 'Complete full course'),
(3, 3, 3, 3, '200mg as needed', 'For pain relief');

-- Queries to verify relationships and constraints
SELECT 'Departments' as table_name, COUNT(*) as record_count FROM Department
UNION ALL
SELECT 'Doctors', COUNT(*) FROM Doctor
UNION ALL
SELECT 'Patients', COUNT(*) FROM Patient
UNION ALL
SELECT 'Appointments', COUNT(*) FROM Appointment
UNION ALL
SELECT 'Prescriptions', COUNT(*) FROM Prescription;

-- Show Doctor-Patient relationships through appointments
SELECT d.FirstName || ' ' || d.LastName as Doctor,
       p.FirstName || ' ' || p.LastName as Patient,
       a.AppointmentDate,
       a.Status
FROM Doctor d
JOIN Appointment a ON d.DoctorID = a.DoctorID
JOIN Patient p ON a.PatientID = p.PatientID
ORDER BY a.AppointmentDate;
