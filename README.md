# Library Management System — SQL Database & Analytics

![Library Management System](assets/library_banner.png)

A relational database and SQL analytics project built in **PostgreSQL** to model and analyze library operations across branches, staff, book inventory, members, borrowing records, and returns.

> *This guided mini project was built to practice designing normalized relational schemas with primary/foreign-key constraints, writing CRUD operations, and answering operational questions with multi-table SQL `JOIN`s and aggregations.*

---

## Tech Stack

| Component | Tools |
| :--- | :--- |
| **Database** | PostgreSQL |
| **Database Tooling** | pgAdmin 4 (ERD & SQL Query Tool) |
| **Source Datasets** | Microsoft Excel (`.xlsx` tables) |
| **Core SQL Skills** | DDL (`CREATE TABLE`, `ALTER TABLE`), PK/FK/Unique constraints, CRUD, `INNER JOIN`, `LEFT JOIN`, self-`JOIN`, `GROUP BY`, `HAVING`, date intervals |

---

## Database Schema & ERD

![Library Database ERD](assets/library_erd.png)

The schema (`sql/Schema.sql`) defines **6 normalized tables** linked by primary keys, foreign keys, and a unique return constraint (`uq_return_issued`):

| Table | Purpose | Key Constraints |
| :--- | :--- | :--- |
| `branch` | Library branch locations & managers | `PK: branch_id` |
| `employees` | Staff roles, salaries, and assigned branch | `PK: emp_id`, `FK: branch_id -> branch(branch_id)` |
| `books` | Book catalog, category, rental price & availability | `PK: isbn` |
| `members` | Registered library members & registration dates | `PK: member_id` |
| `issued_status` | Book borrowing transactions | `PK: issued_id`, `FK: issued_member_id -> members`, `FK: issued_book_isbn -> books`, `FK: issued_emp_id -> employees` |
| `return_status` | Book return records | `PK: return_id`, `FK & UNIQUE: issued_id -> issued_status` |

---

## SQL Questions & Queries (`sql/queries.sql`)

### Part 1: CRUD Operations (`Q1`–`Q4`)

**Q1. Insert a new book record into the `books` table.**
```sql
INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

SELECT * FROM books
WHERE isbn = '978-1-60129-456-2';
```

**Q2. Update an existing member's address.**
```sql
UPDATE members
SET member_address = '125 Main St'
WHERE member_id = 'C101';

SELECT * FROM members
WHERE member_id = 'C101';
```

**Q3. Delete a record from the `issued_status` table (`issued_id = 'IS121'`).**
```sql
DELETE FROM issued_status
WHERE issued_id = 'IS121';
```

**Q4. Retrieve all books issued by a specific employee (`emp_id = 'E101'`).**
```sql
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';
```

---

### Part 2: Data Analysis & Reporting Queries (`Q5`–`Q13`)

**Q5. List employees who have processed more than one book issue.**
```sql
SELECT
    ist.issued_emp_id,
    e.emp_name,
    COUNT(ist.issued_id) AS total_books_issued
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
GROUP BY ist.issued_emp_id, e.emp_name
HAVING COUNT(ist.issued_id) > 1;
```

**Q6. Retrieve all books in a specific category (`'Classic'`).**
```sql
SELECT * FROM books
WHERE category = 'Classic';
```

**Q7. Find total rental income and issue count by book category.**
```sql
SELECT
    b.category,
    SUM(b.rental_price) AS total_rental_income,
    COUNT(ist.issued_id) AS total_issues
FROM books AS b
JOIN issued_status AS ist
    ON ist.issued_book_isbn = b.isbn
GROUP BY b.category
ORDER BY total_rental_income DESC;
```

**Q8. List members who registered in the last 180 days.**
```sql
SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';
```

**Q9. List employees with their branch details and branch manager's name.**
```sql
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
```

**Q10. Retrieve the list of issued books that have not yet been returned.**
```sql
SELECT
    DISTINCT ist.issued_book_name
FROM issued_status AS ist
LEFT JOIN return_status AS rs
    ON ist.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;
```

**Q11. Identify members with overdue books (assuming a 30-day return period).**
```sql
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
```

**Q12. Generate a branch performance report showing books issued, books returned, and total rental revenue.**
```sql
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
```

**Q13. Find the top 3 employees who have processed the most book issues.**
```sql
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
```

---

## Repository Structure

```text
Library_Management_System/
├── assets/
│   ├── library_banner.png
│   └── library_erd.png
├── data/
│   ├── books.xlsx
│   ├── branch.xlsx
│   ├── employees.xlsx
│   ├── issued_status.xlsx
│   ├── members.xlsx
│   └── return_status.xlsx
├── sql/
│   ├── Schema.sql
│   └── queries.sql
├── .gitignore
└── README.md
```

| File | Description |
| :--- | :--- |
| `sql/Schema.sql` | PostgreSQL DDL script creating all 6 tables, primary/foreign keys, and unique constraints |
| `sql/queries.sql` | Clean SQL script containing all 13 CRUD and analytical queries (`Q1`–`Q13`) |
| `assets/library_erd.png` | Entity-Relationship Diagram generated in pgAdmin 4 |
| `assets/library_banner.png` | Project banner image |
| `data/*.xlsx` | Source datasets for each table (`books`, `branch`, `employees`, `members`, `issued_status`, `return_status`) |

---

## How to Run Locally

1. Create a PostgreSQL database (e.g., `library_db`) in pgAdmin or `psql`.
2. Execute `sql/Schema.sql` to create the tables and foreign-key relationships.
3. Import the 6 `.xlsx` datasets from `data/` (in parent-to-child order: `branch` → `employees` → `books` → `members` → `issued_status` → `return_status`).
4. Run the queries in `sql/queries.sql`.
