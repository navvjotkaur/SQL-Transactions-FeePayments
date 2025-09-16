-- SQL Script: StudentEnrollments Transaction and Locking Demo

-- Step 1: Create Table
DROP TABLE IF EXISTS StudentEnrollments;

CREATE TABLE StudentEnrollments (
    enrollment_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    enrollment_date DATE NOT NULL,
    UNIQUE (student_name, course_id)
);

-- Step 2: Insert Initial Data
INSERT INTO StudentEnrollments 
VALUES
(1, 'Ashish', 'CSE101', '2024-07-01'),
(2, 'Smaran', 'CSE102', '2024-07-01'),
(3, 'Vaibhav', 'CSE101', '2024-07-01');

-------------------------------------------------------------
-- Part A: Prevent Duplicate Enrollments Using Locking
-------------------------------------------------------------

-- User A
START TRANSACTION;
INSERT INTO StudentEnrollments 
VALUES (4, 'Ashish', 'CSE101', CURDATE());
COMMIT;

-- User B (will fail due to unique constraint)
START TRANSACTION;
INSERT INTO StudentEnrollments 
VALUES (5, 'Ashish', 'CSE101', CURDATE());
COMMIT;

-------------------------------------------------------------
-- Part B: Use SELECT FOR UPDATE to Lock Student Record
-------------------------------------------------------------

-- User A
START TRANSACTION;
SELECT * FROM StudentEnrollments
WHERE student_name = 'Ashish' AND course_id = 'CSE101'
FOR UPDATE;
-- User A keeps transaction open here

-- User B (will be blocked until User A commits/rolls back)
START TRANSACTION;
UPDATE StudentEnrollments
SET enrollment_date = '2024-07-15'
WHERE student_name = 'Ashish' AND course_id = 'CSE101';
COMMIT;

-------------------------------------------------------------
-- Part C: Demonstrate Locking Preserving Consistency
-------------------------------------------------------------

-- User A
START TRANSACTION;
SELECT * FROM StudentEnrollments
WHERE student_name = 'Ashish' AND course_id = 'CSE101'
FOR UPDATE;
UPDATE StudentEnrollments
SET enrollment_date = '2024-08-01'
WHERE student_name = 'Ashish' AND course_id = 'CSE101';
COMMIT;

-- User B (run concurrently)
START TRANSACTION;
SELECT * FROM StudentEnrollments
WHERE student_name = 'Ashish' AND course_id = 'CSE101'
FOR UPDATE;
UPDATE StudentEnrollments
SET enrollment_date = '2024-08-15'
WHERE student_name = 'Ashish' AND course_id = 'CSE101';
COMMIT;

-- Final check
SELECT * FROM StudentEnrollments;
