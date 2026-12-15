-- ============================================================
-- PROJECT: Student Enrollment Database - SQL Analysis
-- DIALECT: MySQL 8.0+
-- PURPOSE: Practice filtering, sorting, grouping, joins,
--          aggregate functions, and subqueries.
--
-- Run this file AFTER StudentEnrollments_Transactions.sql
-- in the same database/schema.
-- ============================================================

-- STEP 1: Inspect the existing enrollment data
SELECT *
FROM StudentEnrollments;

-- STEP 2: SELECT specific columns
SELECT student_name, course_id, enrollment_date
FROM StudentEnrollments;

-- STEP 3: WHERE - filter enrollments for one course
SELECT *
FROM StudentEnrollments
WHERE course_id = 'CSE101';

-- STEP 4: WHERE with multiple conditions
SELECT *
FROM StudentEnrollments
WHERE course_id = 'CSE101'
  AND enrollment_date >= '2024-07-01';

-- STEP 5: ORDER BY - most recent enrollments first
SELECT *
FROM StudentEnrollments
ORDER BY enrollment_date DESC, student_name ASC;

-- STEP 6: Aggregate functions - overall summary
SELECT
    COUNT(*) AS total_enrollments,
    COUNT(DISTINCT student_name) AS unique_students,
    COUNT(DISTINCT course_id) AS courses_offered,
    MIN(enrollment_date) AS first_enrollment,
    MAX(enrollment_date) AS latest_enrollment
FROM StudentEnrollments;

-- STEP 7: GROUP BY - enrollment count per course
SELECT
    course_id,
    COUNT(*) AS total_enrollments
FROM StudentEnrollments
GROUP BY course_id;

-- STEP 8: HAVING - courses with more than one enrollment
SELECT
    course_id,
    COUNT(*) AS total_enrollments
FROM StudentEnrollments
GROUP BY course_id
HAVING COUNT(*) > 1;

-- STEP 9: JOIN - create a small course lookup table
CREATE TABLE IF NOT EXISTS Courses (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL
);

-- Insert or refresh sample course details safely
INSERT INTO Courses (course_id, course_name, department)
VALUES
    ('CSE101', 'Computer Science Fundamentals', 'CSE'),
    ('CSE102', 'Database Systems', 'CSE'),
    ('IT101', 'Information Technology Basics', 'IT')
ON DUPLICATE KEY UPDATE
    course_name = VALUES(course_name),
    department = VALUES(department);

-- STEP 10: INNER JOIN - enrollments with matching course details
SELECT
    se.enrollment_id,
    se.student_name,
    se.course_id,
    c.course_name,
    c.department,
    se.enrollment_date
FROM StudentEnrollments AS se
INNER JOIN Courses AS c
    ON se.course_id = c.course_id;

-- STEP 11: LEFT JOIN - include enrollments even without course details
SELECT
    se.enrollment_id,
    se.student_name,
    se.course_id,
    c.course_name
FROM StudentEnrollments AS se
LEFT JOIN Courses AS c
    ON se.course_id = c.course_id;

-- STEP 12: Subquery - students enrolled in a course
-- whose enrollment count is above the average course count
SELECT
    student_name,
    course_id
FROM StudentEnrollments
WHERE course_id IN (
    SELECT course_id
    FROM StudentEnrollments
    GROUP BY course_id
    HAVING COUNT(*) > (
        SELECT AVG(course_total)
        FROM (
            SELECT COUNT(*) AS course_total
            FROM StudentEnrollments
            GROUP BY course_id
        ) AS course_counts
    )
);

-- STEP 13: NOT EXISTS - courses with no enrollments
SELECT
    c.course_id,
    c.course_name
FROM Courses AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM StudentEnrollments AS se
    WHERE se.course_id = c.course_id
);

-- STEP 14: Final enrollment summary by department
SELECT
    c.department,
    COUNT(*) AS total_enrollments,
    COUNT(DISTINCT se.student_name) AS unique_students
FROM StudentEnrollments AS se
INNER JOIN Courses AS c
    ON se.course_id = c.course_id
GROUP BY c.department
ORDER BY total_enrollments DESC;

-- END OF ANALYSIS SCRIPT
