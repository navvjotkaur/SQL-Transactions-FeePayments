-- ============================================================
-- PROJECT: Student Enrollment and Fee Payment Analysis
-- DATABASE: student_enrollment_db
-- DIALECT: MySQL 8.4+
-- DESCRIPTION:
--   A small relational database project covering table creation,
--   constraints, sample data, filtering, sorting, aggregation,
--   joins, subqueries, and fee-payment analysis.
--
-- SAFETY:
--   This script does NOT drop existing tables or databases.
--   INSERT ... ON DUPLICATE KEY UPDATE keeps the sample data
--   repeatable when this file is run more than once.
--
-- RUN:
--   Open the MySQL client and execute:
--   SOURCE /absolute/path/to/StudentEnrollment_FeePayments_Project.sql;
-- ============================================================

-- 1. Create and select the project database
CREATE DATABASE IF NOT EXISTS student_enrollment_db;
USE student_enrollment_db;

-- 2. Create the enrollment table
CREATE TABLE IF NOT EXISTS StudentEnrollments (
    enrollment_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    enrollment_date DATE NOT NULL,
    UNIQUE KEY uq_student_course (student_name, course_id)
) ENGINE=InnoDB;

-- 3. Insert the nine sample enrollments used in this project
INSERT INTO StudentEnrollments
    (enrollment_id, student_name, course_id, enrollment_date)
VALUES
    (1, 'Aisha', 'CSE101', '2024-07-01'),
    (2, 'Rahul', 'CSE102', '2024-07-02'),
    (3, 'Neha',  'CSE101', '2024-07-03'),
    (4, 'Kabir', 'CSE103', '2024-07-04'),
    (5, 'Aisha', 'CSE102', '2024-07-05'),
    (6, 'Priya', 'CSE103', '2024-07-06'),
    (7, 'Rahul', 'CSE101', '2024-07-07'),
    (8, 'Meera', 'CSE102', '2024-07-08'),
    (9, 'Aisha', 'CSE103', '2024-07-09')
ON DUPLICATE KEY UPDATE
    student_name = VALUES(student_name),
    course_id = VALUES(course_id),
    enrollment_date = VALUES(enrollment_date);

-- 4. Create a course lookup table
CREATE TABLE IF NOT EXISTS Courses (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    course_fee DECIMAL(10, 2) NOT NULL,
    CHECK (course_fee >= 0)
) ENGINE=InnoDB;

-- 5. Insert course details
INSERT INTO Courses (course_id, course_name, department, course_fee)
VALUES
    ('CSE101', 'Computer Science Fundamentals', 'CSE', 30000.00),
    ('CSE102', 'Database Management Systems', 'CSE', 28000.00),
    ('CSE103', 'Data Structures and Algorithms', 'CSE', 32000.00),
    ('IT101',  'Information Technology Basics', 'IT', 26000.00)
ON DUPLICATE KEY UPDATE
    course_name = VALUES(course_name),
    department = VALUES(department),
    course_fee = VALUES(course_fee);

-- 6. Create the fee payments table
CREATE TABLE IF NOT EXISTS FeePayments (
    payment_id INT PRIMARY KEY,
    enrollment_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    CONSTRAINT fk_payment_enrollment
        FOREIGN KEY (enrollment_id)
        REFERENCES StudentEnrollments(enrollment_id),
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT chk_payment_status
        CHECK (payment_status IN ('PAID', 'PENDING', 'FAILED'))
) ENGINE=InnoDB;

-- 7. Insert sample fee payment records.
-- Enrollment 9 intentionally has no payment record so that
-- LEFT JOIN and NOT EXISTS queries return a useful result.
INSERT INTO FeePayments
    (payment_id, enrollment_id, amount, payment_date, payment_status)
VALUES
    (1, 1, 15000.00, '2024-07-10', 'PAID'),
    (2, 2, 28000.00, '2024-07-11', 'PAID'),
    (3, 3,  5000.00, '2024-07-12', 'PENDING'),
    (4, 4, 32000.00, '2024-07-13', 'PAID'),
    (5, 5, 10000.00, '2024-07-14', 'PAID'),
    (6, 6, 12000.00, '2024-07-15', 'PENDING'),
    (7, 7, 30000.00, '2024-07-16', 'PAID'),
    (8, 8,  8000.00, '2024-07-17', 'FAILED')
ON DUPLICATE KEY UPDATE
    enrollment_id = VALUES(enrollment_id),
    amount = VALUES(amount),
    payment_date = VALUES(payment_date),
    payment_status = VALUES(payment_status);

-- ============================================================
-- SQL ANALYSIS QUERIES
-- ============================================================

-- 8. SELECT: view all enrollments
SELECT *
FROM StudentEnrollments;

-- 9. SELECT specific columns
SELECT student_name, course_id, enrollment_date
FROM StudentEnrollments;

-- 10. WHERE: filter enrollments for one course
SELECT *
FROM StudentEnrollments
WHERE course_id = 'CSE101';

-- 11. WHERE with AND: apply two conditions
SELECT *
FROM StudentEnrollments
WHERE course_id = 'CSE101'
  AND enrollment_date >= '2024-07-01';

-- 12. ORDER BY: show the latest enrollments first
SELECT *
FROM StudentEnrollments
ORDER BY enrollment_date DESC, student_name ASC;

-- 13. Aggregate functions: summarize enrollment records
SELECT
    COUNT(*) AS total_enrollments,
    COUNT(DISTINCT student_name) AS unique_students,
    COUNT(DISTINCT course_id) AS courses_with_enrollments,
    MIN(enrollment_date) AS first_enrollment_date,
    MAX(enrollment_date) AS latest_enrollment_date
FROM StudentEnrollments;

-- 14. GROUP BY: count enrollments for each course
SELECT
    course_id,
    COUNT(*) AS total_enrollments
FROM StudentEnrollments
GROUP BY course_id
ORDER BY total_enrollments DESC;

-- 15. HAVING: show courses with at least three enrollments
SELECT
    course_id,
    COUNT(*) AS total_enrollments
FROM StudentEnrollments
GROUP BY course_id
HAVING COUNT(*) >= 3;

-- 16. INNER JOIN: combine enrollment and course details
SELECT
    se.enrollment_id,
    se.student_name,
    c.course_name,
    c.department,
    c.course_fee,
    se.enrollment_date
FROM StudentEnrollments AS se
INNER JOIN Courses AS c
    ON se.course_id = c.course_id
ORDER BY se.enrollment_id;

-- 17. LEFT JOIN: include enrollments even when no payment exists
SELECT
    se.enrollment_id,
    se.student_name,
    se.course_id,
    fp.amount,
    fp.payment_status
FROM StudentEnrollments AS se
LEFT JOIN FeePayments AS fp
    ON se.enrollment_id = fp.enrollment_id
ORDER BY se.enrollment_id;

-- 18. GROUP BY with JOIN: summarize payment amounts by status
SELECT
    payment_status,
    COUNT(*) AS number_of_payments,
    SUM(amount) AS total_amount
FROM FeePayments
GROUP BY payment_status
ORDER BY total_amount DESC;

-- 19. Fee balance: count only payments marked PAID
SELECT
    se.enrollment_id,
    se.student_name,
    c.course_name,
    c.course_fee,
    COALESCE(
        SUM(CASE WHEN fp.payment_status = 'PAID'
                 THEN fp.amount ELSE 0 END),
        0
    ) AS amount_paid,
    c.course_fee - COALESCE(
        SUM(CASE WHEN fp.payment_status = 'PAID'
                 THEN fp.amount ELSE 0 END),
        0
    ) AS balance_due
FROM StudentEnrollments AS se
INNER JOIN Courses AS c
    ON se.course_id = c.course_id
LEFT JOIN FeePayments AS fp
    ON se.enrollment_id = fp.enrollment_id
GROUP BY
    se.enrollment_id,
    se.student_name,
    c.course_name,
    c.course_fee
ORDER BY balance_due DESC;

-- 20. Subquery: find payments greater than the average payment
SELECT
    payment_id,
    enrollment_id,
    amount,
    payment_status
FROM FeePayments
WHERE amount > (
    SELECT AVG(amount)
    FROM FeePayments
);

-- 21. Subquery: find courses priced above the average course fee
SELECT
    course_id,
    course_name,
    course_fee
FROM Courses
WHERE course_fee > (
    SELECT AVG(course_fee)
    FROM Courses
);

-- 22. NOT EXISTS: find courses with no student enrollments
SELECT
    c.course_id,
    c.course_name
FROM Courses AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM StudentEnrollments AS se
    WHERE se.course_id = c.course_id
);

-- 23. NOT EXISTS: find enrollments with no payment record
SELECT
    se.enrollment_id,
    se.student_name,
    se.course_id
FROM StudentEnrollments AS se
WHERE NOT EXISTS (
    SELECT 1
    FROM FeePayments AS fp
    WHERE fp.enrollment_id = se.enrollment_id
);

-- 24. Final summary: enrollment count and paid fees by department
SELECT
    c.department,
    COUNT(DISTINCT se.enrollment_id) AS total_enrollments,
    COALESCE(SUM(
        CASE WHEN fp.payment_status = 'PAID'
             THEN fp.amount ELSE 0 END
    ), 0) AS total_paid
FROM Courses AS c
LEFT JOIN StudentEnrollments AS se
    ON c.course_id = se.course_id
LEFT JOIN FeePayments AS fp
    ON se.enrollment_id = fp.enrollment_id
GROUP BY c.department
ORDER BY total_paid DESC;

-- ============================================================
-- END OF PROJECT SCRIPT
-- ============================================================
