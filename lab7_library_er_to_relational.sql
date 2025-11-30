-- Lab 7: Library System - ER to Relational Schema Conversion #postgres
-- Sections:
-- a) Create tables for Book, Member, Borrow, and Author
-- b) Apply entity and referential integrity constraints (PK, FK, UNIQUE)
-- c) Identify any weak entity and represent it in SQL

/*
ER Diagram Conceptual Design:
Entities:
- Book (BookID PK, Title, ISBN, PublicationYear, Category)
- Author (AuthorID PK, Name, Email, Biography)
- Member (MemberID PK, Name, Address, Phone, JoinDate)
- Borrow (BorrowID PK, BorrowDate, DueDate, ReturnDate)

Relationships:
- Book written_by Author (M:N) - Book can have multiple authors
- Member borrows Book (M:N) - Member can borrow multiple books
- Borrow is a weak entity depending on both Member and Book

Weak Entity:
- Borrow (depends on Member and Book for its existence)
*/

-- a) Create tables for Book, Member, Borrow, and Author
DROP TABLE IF EXISTS Borrow;
DROP TABLE IF EXISTS Book_Author; -- Junction table for M:N relationship
DROP TABLE IF EXISTS Book;
DROP TABLE IF EXISTS Author;
DROP TABLE IF EXISTS Member;

CREATE TABLE Author (
    AuthorID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Biography TEXT
);

CREATE TABLE Member (
    MemberID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Phone VARCHAR(20) UNIQUE,
    JoinDate DATE DEFAULT CURRENT_DATE,
    CONSTRAINT chk_member_phone CHECK (Phone ~ '^\d{10,15}$')
);

CREATE TABLE Book (
    BookID SERIAL PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    ISBN VARCHAR(13) UNIQUE NOT NULL,
    PublicationYear INT CHECK (PublicationYear >= 1000 AND PublicationYear <= EXTRACT(YEAR FROM CURRENT_DATE)),
    Category VARCHAR(50),
    TotalCopies INT DEFAULT 1 CHECK (TotalCopies > 0),
    AvailableCopies INT DEFAULT 1 CHECK (AvailableCopies >= 0 AND AvailableCopies <= TotalCopies)
);

-- Junction table for Book-Author M:N relationship
CREATE TABLE Book_Author (
    BookID INT NOT NULL,
    AuthorID INT NOT NULL,
    PRIMARY KEY (BookID, AuthorID),
    CONSTRAINT fk_bookauthor_book
        FOREIGN KEY (BookID) REFERENCES Book(BookID)
        ON DELETE CASCADE,
    CONSTRAINT fk_bookauthor_author
        FOREIGN KEY (AuthorID) REFERENCES Author(AuthorID)
        ON DELETE CASCADE
);

-- c) Weak entity representation: Borrow depends on Member and Book
CREATE TABLE Borrow (
    BorrowID SERIAL,
    MemberID INT NOT NULL,
    BookID INT NOT NULL,
    BorrowDate DATE NOT NULL DEFAULT CURRENT_DATE,
    DueDate DATE NOT NULL,
    ReturnDate DATE,
    -- Composite primary key includes foreign keys (weak entity characteristic)
    PRIMARY KEY (BorrowID, MemberID, BookID),
    -- b) Referential integrity constraints
    CONSTRAINT fk_borrow_member
        FOREIGN KEY (MemberID) REFERENCES Member(MemberID)
        ON DELETE CASCADE,
    CONSTRAINT fk_borrow_book
        FOREIGN KEY (BookID) REFERENCES Book(BookID)
        ON DELETE CASCADE,
    -- Additional integrity constraints
    CONSTRAINT chk_borrow_dates CHECK (DueDate > BorrowDate),
    CONSTRAINT chk_return_date CHECK (ReturnDate IS NULL OR ReturnDate >= BorrowDate)
);

-- Create indexes for better performance
CREATE INDEX idx_book_title ON Book(Title);
CREATE INDEX idx_member_name ON Member(Name);
CREATE INDEX idx_author_name ON Author(Name);
CREATE INDEX idx_borrow_dates ON Borrow(BorrowDate, DueDate);

-- Sample data to demonstrate the relationships
INSERT INTO Author (Name, Email, Biography) VALUES
('J.K. Rowling', 'jk.rowling@author.com', 'British author, best known for Harry Potter series'),
('Stephen King', 'stephen.king@author.com', 'American author of horror, supernatural fiction, suspense'),
('Agatha Christie', 'agatha.christie@author.com', 'English writer known for detective novels');

INSERT INTO Member (Name, Address, Phone, JoinDate) VALUES
('Alice Johnson', '123 Library Lane, Bookville', '5551234567', '2023-01-15'),
('Bob Smith', '456 Reading Road, Literary Town', '5559876543', '2023-02-20'),
('Carol Williams', '789 Novel Street, Fiction City', '5554567890', '2023-03-10');

INSERT INTO Book (Title, ISBN, PublicationYear, Category, TotalCopies, AvailableCopies) VALUES
('Harry Potter and the Sorcerer''s Stone', '978-0747532699', 1997, 'Fantasy', 3, 2),
('The Shining', '978-0307743657', 1977, 'Horror', 2, 1),
('Murder on the Orient Express', '978-0007119318', 1934, 'Mystery', 2, 2),
('Harry Potter and the Chamber of Secrets', '978-0747538423', 1998, 'Fantasy', 2, 1);

-- Link books to authors (M:N relationship)
INSERT INTO Book_Author (BookID, AuthorID) VALUES
(1, 1), -- Harry Potter 1 - J.K. Rowling
(2, 2), -- The Shining - Stephen King
(3, 3), -- Murder on the Orient Express - Agatha Christie
(4, 1); -- Harry Potter 2 - J.K. Rowling

-- Demonstrate borrowing (weak entity in action)
INSERT INTO Borrow (BorrowID, MemberID, BookID, BorrowDate, DueDate) VALUES
(1, 1, 1, '2024-01-10', '2024-01-24'), -- Alice borrows Harry Potter 1
(2, 2, 2, '2024-01-12', '2024-01-26'), -- Bob borrows The Shining
(3, 1, 3, '2024-01-15', '2024-01-29'), -- Alice borrows Murder on the Orient Express
(4, 3, 4, '2024-01-16', '2024-01-30'); -- Carol borrows Harry Potter 2

-- Update available copies based on borrowings
UPDATE Book SET AvailableCopies = AvailableCopies - 1 WHERE BookID IN (1, 2, 3, 4);

-- Return a book to demonstrate the weak entity lifecycle
UPDATE Borrow SET ReturnDate = '2024-01-20' WHERE BorrowID = 2 AND MemberID = 2 AND BookID = 2;
UPDATE Book SET AvailableCopies = AvailableCopies + 1 WHERE BookID = 2;

-- Queries to verify entity and referential integrity
SELECT 'Authors' as table_name, COUNT(*) as count FROM Author
UNION ALL
SELECT 'Members', COUNT(*) FROM Member
UNION ALL
SELECT 'Books', COUNT(*) FROM Book
UNION ALL
SELECT 'Book_Author Relationships', COUNT(*) FROM Book_Author
UNION ALL
SELECT 'Borrow Records (Weak Entity)', COUNT(*) FROM Borrow;

-- Show the weak entity nature: Borrow records with their dependent entities
SELECT m.Name as Member,
       b.Title as Book,
       br.BorrowDate,
       br.DueDate,
       br.ReturnDate,
       CASE 
           WHEN br.ReturnDate IS NULL THEN 'Currently Borrowed'
           ELSE 'Returned'
       END as Status
FROM Borrow br
JOIN Member m ON br.MemberID = m.MemberID
JOIN Book b ON br.BookID = b.BookID
ORDER BY br.BorrowDate;

-- Demonstrate M:N relationship between Books and Authors
SELECT b.Title as Book,
       STRING_AGG(a.Name, ', ') as Authors
FROM Book b
LEFT JOIN Book_Author ba ON b.BookID = ba.BookID
LEFT JOIN Author a ON ba.AuthorID = a.AuthorID
GROUP BY b.BookID, b.Title
ORDER BY b.Title;

-- Test referential integrity (this would fail if uncommented)
-- INSERT INTO Borrow (BorrowID, MemberID, BookID, BorrowDate, DueDate) 
-- VALUES (5, 999, 1, '2024-01-20', '2024-02-03'); -- Invalid MemberID
-- INSERT INTO Book_Author (BookID, AuthorID) VALUES (999, 1); -- Invalid BookID
