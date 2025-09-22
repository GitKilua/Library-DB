CREATE DATABASE kenyan_university_library;
USE kenyan_university_library;
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
-- 2. students table
-- Tracks registered university students who borrow books.
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    faculty VARCHAR(100) NOT NULL,
    year_of_study INT NOT NULL CHECK (year_of_study BETWEEN 1 AND 5)
);
-- 3. librarians table
-- Handles staff responsible for managing loans and inventory.
CREATE TABLE librarians (
    librarian_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(100) NOT NULL
);
-- 4. shelves table
-- Maps physical locations in the library.
CREATE TABLE shelves (
    shelf_id INT AUTO_INCREMENT PRIMARY KEY,
    section VARCHAR(50) NOT NULL,
    floor INT NOT NULL CHECK (floor >= 0)
);

-- 5. books table
-- Stores metadata about each book. Depends on categories.
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    isbn VARCHAR(13) UNIQUE,
    category_id INT NOT NULL,
    publisher VARCHAR(100),
    publication_year INT CHECK (publication_year > 0),
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT ON UPDATE CASCADE
);
-- 6. copies table
-- Tracks physical copies of books. Depends on books and shelves.
CREATE TABLE copies (
    copy_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    shelf_id INT NOT NULL,
    status ENUM('Available', 'Loaned', 'Damaged', 'Lost') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (shelf_id) REFERENCES shelves(shelf_id) ON DELETE RESTRICT ON UPDATE CASCADE
);
-- 7. loans table
-- Tracks borrowing activity. Depends on students, copies, and librarians.
-- Implements a many-to-many relationship between students and copies via loans.
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    copy_id INT NOT NULL,
    librarian_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE
);
-- Link to students table
ALTER TABLE loans
ADD CONSTRAINT fk_loans_student
FOREIGN KEY (student_id)
REFERENCES students(student_id)
ON DELETE RESTRICT ON UPDATE CASCADE;

-- Link to copies table
ALTER TABLE loans
ADD CONSTRAINT fk_loans_copy
FOREIGN KEY (copy_id)
REFERENCES copies(copy_id)
ON DELETE RESTRICT ON UPDATE CASCADE;

-- Link to librarians table
ALTER TABLE loans
ADD CONSTRAINT fk_loans_librarian
FOREIGN KEY (librarian_id)
REFERENCES librarians(librarian_id)
ON DELETE RESTRICT ON UPDATE CASCADE;


CREATE INDEX idx_loans_student_id ON loans(student_id);
CREATE INDEX idx_loans_copy_id ON loans(copy_id);
CREATE INDEX idx_books_category_id ON books(category_id);
CREATE INDEX idx_copies_book_id ON copies(book_id);
CREATE INDEX idx_copies_status ON copies(status);




-- insert begins here !!Just in case
-- Categories: 5 records
INSERT INTO categories (name) VALUES 
('Engineering'), 
('Literature'), 
('Medicine'), 
('Business'), 
('Computer Science');

-- Students: 15 records (representing "characters" in the system)
INSERT INTO students (name, email, faculty, year_of_study) VALUES 
('John Doe', 'john.doe@university.ac.ke', 'Engineering', 2),
('Jane Mwangi', 'jane.mwangi@university.ac.ke', 'Literature', 3),
('Ahmed Ali', 'ahmed.ali@university.ac.ke', 'Medicine', 1),
('Fatima Hassan', 'fatima.hassan@university.ac.ke', 'Business', 4),
('Peter Ochieng', 'peter.ochieng@university.ac.ke', 'Engineering', 1),
('Mary Wanjiku', 'mary.wanjiku@university.ac.ke', 'Literature', 5),
('David Kimani', 'david.kimani@university.ac.ke', 'Computer Science', 3),
('Aisha Mohammed', 'aisha.mohammed@university.ac.ke', 'Medicine', 2),
('Joseph Otieno', 'joseph.otieno@university.ac.ke', 'Business', 1),
('Sarah Ndungu', 'sarah.ndungu@university.ac.ke', 'Computer Science', 4),
('Michael Njoroge', 'michael.njoroge@university.ac.ke', 'Engineering', 4),
('Elizabeth Chelangat', 'elizabeth.chelangat@university.ac.ke', 'Literature', 2),
('Samuel Kipchoge', 'samuel.kipchoge@university.ac.ke', 'Medicine', 5),
('Rachel Wambui', 'rachel.wambui@university.ac.ke', 'Business', 3),
('Kevin Mutua', 'kevin.mutua@university.ac.ke', 'Computer Science', 1);


-- Librarians: 5 records (additional "characters"; total people: 20)
INSERT INTO librarians (name, email, role) VALUES 
('Mary Wanjiku', 'mary.wanjiku-lib@university.ac.ke', 'Head Librarian'),
('Peter Omondi', 'peter.omondi@university.ac.ke', 'Assistant Librarian'),
('Lydia Chebet', 'lydia.chebet@university.ac.ke', 'Cataloguer'),
('James Kiprop', 'james.kiprop@university.ac.ke', 'Circulation Officer'),
('Grace Muthoni', 'grace.muthoni@university.ac.ke', 'Archivist');

-- Shelves: 5 records
INSERT INTO shelves (section, floor) VALUES 
('A1', 1), 
('B2', 2),
('C3', 1),
('D4', 2),
('E5', 3);

-- Books: 10 records (across categories)
ALTER TABLE books MODIFY isbn VARCHAR(20);
INSERT INTO books (title, isbn, category_id, publisher, publication_year) VALUES 
(' Algorithms', '978-0262033848', 1, 'MIT Press', 2009),
('To Kill a Mockingbird', '978-0061120084', 2, 'Harper Perennial', 1960),
('Gray\'s Anatomy', '978-0702052309', 3, 'Elsevier', 2015),
('Principles of Economics', '978-1305971493', 4, 'Cengage Learning', 2017),
('Clean Code: A Handbook of Agile Software Craftsmanship', '978-0132350884', 5, 'Prentice Hall', 2008),
('Things Fall Apart', '978-0385474542', 2, 'Anchor Books', 1958),
('The Intelligent Investor', '978-0060555665', 4, 'HarperBusiness', 1949),
('Operating System Concepts', '978-1118063330', 5, 'Wiley', 2011),
('Harrison\'s Principles of Internal Medicine', '978-0071802154', 3, 'McGraw-Hill', 2015),
('Structural Analysis', '978-0133942842', 1, 'Pearson', 2017);


-- Copies: 20 records (multiple copies per book, various statuses; expanded for more loans)
INSERT INTO copies (book_id, shelf_id, status) VALUES 
(1, 1, 'Available'),
(1, 2, 'Loaned'),
(1, 3, 'Available'),
(2, 1, 'Available'),
(2, 4, 'Damaged'),
(3, 3, 'Loaned'),
(4, 2, 'Available'),
(5, 5, 'Available'),
(6, 1, 'Loaned'),
(7, 4, 'Available'),
(8, 5, 'Damaged'),
(9, 3, 'Available'),
(10, 2, 'Loaned'),
(4, 1, 'Lost'),
(5, 3, 'Available'),
(6, 5, 'Available'),
(7, 1, 'Loaned'),
(8, 2, 'Available'),
(9, 4, 'Damaged'),
(10, 3, 'Available');


-- Loans: 15 records (linking students, copies, and librarians; expanded to include new students)
-- Note: Sample data ensures due_date > loan_date and valid return_dates where applicable.
INSERT INTO loans (student_id, copy_id, librarian_id, loan_date, due_date, return_date) VALUES 
(1, 1, 1, '2023-10-01', '2023-10-15', NULL),
(2, 5, 2, '2023-09-20', '2023-10-05', '2023-10-03'),
(3, 6, 1, '2023-10-10', '2023-10-24', NULL),
(4, 7, 3, '2023-09-15', '2023-09-30', '2023-09-28'),
(5, 2, 4, '2023-10-05', '2023-10-19', NULL),
(6, 9, 5, '2023-08-25', '2023-09-10', '2023-09-08'),
(7, 8, 2, '2023-10-12', '2023-10-26', NULL),
(8, 13, 1, '2023-09-30', '2023-10-14', '2023-10-12'),
(9, 4, 3, '2023-10-08', '2023-10-22', NULL),
(10, 14, 4, '2023-10-02', '2023-10-16', NULL),
(11, 16, 5, '2023-10-03', '2023-10-17', NULL),
(12, 17, 1, '2023-09-25', '2023-10-09', '2023-10-07'),
(13, 18, 2, '2023-10-11', '2023-10-25', NULL),
(14, 19, 3, '2023-09-18', '2023-10-02', '2023-10-01'),
(15, 20, 4, '2023-10-07', '2023-10-21', NULL);


USE kenyan_university_library;

-- 1. Add CHECK constraints 
-- Alter tables to add CHECK constraints for data validation

ALTER TABLE students
  ADD CONSTRAINT chk_year_of_study CHECK (year_of_study BETWEEN 1 AND 5);

ALTER TABLE shelves
  ADD CONSTRAINT chk_floor CHECK (floor >= 0);

ALTER TABLE books
  ADD CONSTRAINT chk_publication_year CHECK (publication_year > 0);

ALTER TABLE loans
  ADD CONSTRAINT chk_due_after_loan CHECK (due_date > loan_date),
  ADD CONSTRAINT chk_return_after_loan CHECK (return_date IS NULL OR return_date >= loan_date);



-- 3. Create a View for current loans with student and book details
CREATE OR REPLACE VIEW current_loans_view AS
SELECT 
    l.loan_id,
    s.name AS student_name,
    b.title AS book_title,
    c.copy_id,
    l.loan_date,
    l.due_date,
    l.return_date,
    lib.name AS librarian_name
FROM loans l
JOIN students s ON l.student_id = s.student_id
JOIN copies c ON l.copy_id = c.copy_id
JOIN books b ON c.book_id = b.book_id
JOIN librarians lib ON l.librarian_id = lib.librarian_id
WHERE l.return_date IS NULL;

-- 4. Create Trigger to update copy status when a loan is inserted or updated

DELIMITER $$

CREATE TRIGGER trg_after_loan_insert
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
  UPDATE copies SET status = 'Loaned' WHERE copy_id = NEW.copy_id;
END$$

CREATE TRIGGER trg_after_loan_update
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
  IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
    UPDATE copies SET status = 'Available' WHERE copy_id = NEW.copy_id;
  END IF;
END$$

DELIMITER ;

-- 5. Stored Procedure to loan a book copy to a student (with transaction and error handling)

DELIMITER $$

CREATE PROCEDURE loan_book_copy(
    IN p_student_id INT,
    IN p_copy_id INT,
    IN p_librarian_id INT,
    IN p_loan_date DATE,
    IN p_due_date DATE
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error occurred during loan transaction';
    END;

    START TRANSACTION;

    -- Check if copy is available
    IF (SELECT status FROM copies WHERE copy_id = p_copy_id) != 'Available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy is not available for loan';
    END IF;

    -- Insert loan record
    INSERT INTO loans(student_id, copy_id, librarian_id, loan_date, due_date)
    VALUES (p_student_id, p_copy_id, p_librarian_id, p_loan_date, p_due_date);

    -- Update copy status handled by trigger

    COMMIT;
END$$

DELIMITER ;

-- 6. Security and Access Control: Create roles and grant privileges

-- Create roles (requires MySQL 8.0+)
CREATE ROLE IF NOT EXISTS librarian_role;
CREATE ROLE IF NOT EXISTS student_role;

-- Grant privileges to librarian_role
GRANT SELECT, INSERT, UPDATE, DELETE ON kenyan_university_library.* TO librarian_role;

-- Grant limited privileges to student_role
GRANT SELECT ON kenyan_university_library.books TO student_role;
GRANT SELECT ON kenyan_university_library.categories TO student_role;
GRANT SELECT ON kenyan_university_library.shelves TO student_role;
GRANT SELECT ON kenyan_university_library.copies TO student_role;
GRANT SELECT ON kenyan_university_library.current_loans_view TO student_role;

-- Example: Assign roles to users (replace 'username'@'host' with actual user)
-- GRANT librarian_role TO 'librarian_user'@'localhost';
-- GRANT student_role TO 'student_user'@'localhost';

-- 7. Example Transaction Usage (manual example)

-- START TRANSACTION;
-- -- Perform multiple related operations here
-- COMMIT;
-- -- Or ROLLBACK; if error occurs

-- 8. Backup and Recovery (outside SQL, example command)
-- mysqldump -u username -p kenyan_university_library > kenyan_university_library_backup.sql

-- ===========================

-- ===========================

-- RELATIONSHIP CONSTRAINTS SUMMARY
-- ========================================
-- The relationship constraints are implemented via FOREIGN KEY constraints in the CREATE TABLE statements above.
-- These enforce referential integrity and define the relationships between tables.
-- Below is a summary of all relationships (One-to-Many, Many-to-Many, etc.):

-- 1. Categories to Books: One-to-Many (One category can have many books; a book belongs to one category)
--    - FK: books.category_id REFERENCES categories.category_id
--    - Action: ON DELETE RESTRICT (prevent deleting category if books exist), ON UPDATE CASCADE

-- 2. Books to Copies: One-to-Many (One book can have many physical copies; a copy belongs to one book)
--    - FK: copies.book_id REFERENCES books.book_id
--    - Action: ON DELETE CASCADE (delete copies if book is deleted), ON UPDATE CASCADE

-- 3. Shelves to Copies: One-to-Many (One shelf can hold many copies; a copy is on one shelf)
--    - FK: copies.shelf_id REFERENCES shelves.shelf_id
--    - Action: ON DELETE RESTRICT (prevent deleting shelf if copies exist), ON UPDATE CASCADE

-- 4. Students to Loans: One-to-Many (One student can have many loans; a loan belongs to one student)
--    - FK: loans.student_id REFERENCES students.student_id
--    - Action: ON DELETE RESTRICT (prevent deleting student if active loans exist), ON UPDATE CASCADE

-- 5. Copies to Loans: One-to-Many (One copy can be part of many loans over time; a loan references one copy)
--    - FK: loans.copy_id REFERENCES copies.copy_id
--    - Action: ON DELETE RESTRICT (prevent deleting copy if currently loaned), ON UPDATE CASCADE

-- 6. Librarians to Loans: One-to-Many (One librarian can issue many loans; a loan is issued by one librarian)
--    - FK: loans.librarian_id REFERENCES librarians.librarian_id
--    - Action: ON DELETE RESTRICT (prevent deleting librarian if they have issued loans), ON UPDATE CASCADE

-- 7. Many-to-Many Relationship: Students <-> Books (via Copies and Loans)
--    - A student can borrow many books (via multiple loans), and a book can be borrowed by many students over time.
--    - Junction tables: copies (for book instances) and loans (for borrowing records).

-- To view foreign keys in MySQL Workbench: Right-click a table > "Table Inspector" > "Foreign Keys" tab.
-- Or query: SELECT * FROM information_schema.KEY_COLUMN_USAGE WHERE 