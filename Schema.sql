-- Library Management System Project 2

-- 1. Create Table
-- Creating branch table
drop table if exists branch;
create table branch
	(
		branch_id varchar(10) primary key,
		manager_id varchar(10),
		branch_address varchar(55),
		contact_no varchar(10)
	);

-- Creating employees table
drop table if exists employees;
create table employees
	(
		emp_id varchar(10) primary key,
        emp_name varchar(55),
        position varchar(55),
        salary int,
        branch_id varchar(25)
    );

-- Creating issued_status table
drop table if exists issued_status;
create table issued_status
	(
		issued_id varchar(10) primary key,
        issued_member_id varchar(10),
        issued_book_name varchar(75),
        issued_date date,
        issued_book_isbn varchar(55),
        issued_emp_id varchar(10)
    );

-- Creating books table
drop table if exists books;
create table books
	(
		isbn varchar(55) primary key,
        book_title varchar(75),
        category varchar(25),
        rental_price float,
        status varchar(10),
        author varchar(55),
        publisher varchar(75)
    );

-- Creating return_status table
drop table if exists return_status;
create table return_status
	(
		return_id varchar(10) primary key,
        issued_id varchar(10),
        return_book_name varchar(75),
        return_date date,
        return_book_isbn varchar(25)
    );

-- Creating members table
drop table if exists members;
create table members
	(
		member_id varchar(10) primary key,
		member_name	varchar(55),
		member_address varchar(25),
		reg_date date
    );

-- FOREIGN KEY
alter table issued_status
add constraint fk_members_id
foreign key (issued_member_id)
references members(member_id);

alter table issued_status
add constraint fk_books_isbn
foreign key (issued_book_isbn)
references books(isbn);

alter table issued_status
add constraint fk_issued_emp_id
foreign key (issued_emp_id)
references employees(emp_id);

alter table employees
add constraint fk_branch_id
foreign key (branch_id)
references branch(branch_id);

alter table return_status
add constraint fk_issued_id
foreign key (issued_id)
references issued_status(issued_id);


select * from members where member_id = 'C103';
select * from issued_status;

ALTER TABLE return_status
ADD CONSTRAINT uq_return_issued UNIQUE (issued_id);




