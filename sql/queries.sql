-- Library Management System - Core CRUD & Analytical SQL Queries (PostgreSQL)

-- ============================================================================
-- PART 1: CRUD OPERATIONS (Q1 - Q4)
-- ============================================================================

-- Q1. Insert a new book record into the books table
INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

SELECT * FROM books
WHERE isbn = '978-1-60129-456-2';

-- Q2. Update an existing member's address
UPDATE members
SET member_address = '125 Main St'
WHERE member_id = 'C101';

SELECT * FROM members
WHERE member_id = 'C101';

-- Q3. Delete a record from the issued_status table
DELETE FROM issued_status
WHERE issued_id = 'IS121';

-- Q4. Retrieve all books issued by a specific employee (emp_id = 'E101')
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';


-- ============================================================================
-- PART 2: DATA ANALYSIS & REPORTING QUERIES (Q5 - Q13)
-- ============================================================================

-- Q5. List employees who have processed more than one book issue
SELECT
    ist.issued_emp_id,
    e.emp_name,
    COUNT(ist.issued_id) AS total_books_issued
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
GROUP BY ist.issued_emp_id, e.emp_name
HAVING COUNT(ist.issued_id) > 1;

-- Q6. Retrieve all books in a specific category ('Classic')
SELECT * FROM books
WHERE category = 'Classic';

-- Q7. Find total rental income and issue count by book category
SELECT
    b.category,
    SUM(b.rental_price) AS total_rental_income,
    COUNT(ist.issued_id) AS total_issues
FROM books AS b
JOIN issued_status AS ist
    ON ist.issued_book_isbn = b.isbn
GROUP BY b.category
ORDER BY total_rental_income DESC;

-- Q8. List members who registered in the last 180 days
SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

-- Q9. List employees with their branch details and branch manager's name
SELECT
    e1.emp_id,
    e1.emp_name,
    e1.position,
    e1.salary,
    b.branch_id,
    b.branch_address,
    e2.emp_name AS manager_name
FROM employees AS e1
JOIN branch AS b
    ON b.branch_id = e1.branch_id
JOIN employees AS e2
    ON b.manager_id = e2.emp_id;

-- Q10. Retrieve the list of issued books that have not yet been returned
SELECT
    DISTINCT ist.issued_book_name
FROM issued_status AS ist
LEFT JOIN return_status AS rs
    ON ist.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;

-- Q11. Identify members with overdue books (assuming a 30-day return period)
SELECT
    ist.issued_member_id,
    m.member_name,
    bk.book_title,
    ist.issued_date,
    CURRENT_DATE - ist.issued_date AS overdue_days
FROM issued_status AS ist
JOIN members AS m
    ON m.member_id = ist.issued_member_id
JOIN books AS bk
    ON bk.isbn = ist.issued_book_isbn
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL
  AND (CURRENT_DATE - ist.issued_date) > 30
ORDER BY ist.issued_member_id;

-- Q12. Branch performance report: books issued, books returned, and total rental revenue
SELECT
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) AS number_books_issued,
    COUNT(rs.return_id) AS number_books_returned,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
JOIN branch AS b
    ON e.branch_id = b.branch_id
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
JOIN books AS bk
    ON ist.issued_book_isbn = bk.isbn
GROUP BY b.branch_id, b.manager_id
ORDER BY total_revenue DESC;

-- Q13. Find the top 3 employees who have processed the most book issues
SELECT
    e.emp_name,
    b.branch_id,
    b.branch_address,
    COUNT(ist.issued_id) AS books_issued
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
JOIN branch AS b
    ON e.branch_id = b.branch_id
GROUP BY e.emp_name, b.branch_id, b.branch_address
ORDER BY books_issued DESC
LIMIT 3;
