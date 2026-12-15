-- ============================================================
-- TRANSACTION AND ROW-LOCKING DEMONSTRATION
-- Database: student_enrollment_db
-- MySQL: 8.0+
--
-- PREREQUISITE:
-- Run StudentEnrollment_FeePayments_Project.sql first.
--
-- This file uses the existing StudentEnrollments table.
-- It does not drop or recreate the table.
-- ============================================================

USE student_enrollment_db;

-- PART 1: Demonstrate duplicate prevention.
-- The UNIQUE constraint on (student_name, course_id) prevents
-- Aisha from enrolling in CSE101 a second time.
-- INSERT IGNORE keeps the demonstration from stopping on an error.

START TRANSACTION;

INSERT IGNORE INTO StudentEnrollments
    (enrollment_id, student_name, course_id, enrollment_date)
VALUES
    (10, 'Aisha', 'CSE101', CURDATE());

SELECT ROW_COUNT() AS rows_inserted;
-- Expected: 0 because this student/course pair already exists.

ROLLBACK;

-- PART 2: Demonstrate COMMIT.
-- This temporary demonstration row is committed, inspected,
-- and then removed so the main sample dataset stays unchanged.

START TRANSACTION;

INSERT INTO StudentEnrollments
    (enrollment_id, student_name, course_id, enrollment_date)
VALUES
    (20, 'Commit Demo', 'IT101', CURDATE())
ON DUPLICATE KEY UPDATE
    enrollment_date = VALUES(enrollment_date);

COMMIT;

SELECT *
FROM StudentEnrollments
WHERE enrollment_id = 20;

DELETE FROM StudentEnrollments
WHERE enrollment_id = 20;

-- PART 3: Demonstrate ROLLBACK.
-- This temporary row is inserted inside a transaction and then
-- rolled back, so it should not remain in the table.

START TRANSACTION;

INSERT INTO StudentEnrollments
    (enrollment_id, student_name, course_id, enrollment_date)
VALUES
    (21, 'Rollback Demo', 'IT101', CURDATE());

ROLLBACK;

SELECT *
FROM StudentEnrollments
WHERE enrollment_id = 21;
-- Expected: 0 rows.

-- PART 4: Demonstrate SELECT ... FOR UPDATE with TWO sessions.
--
-- Do not run the two sessions one after another in the same
-- connection. Open two separate MySQL Terminal windows/sessions.
--
-- SESSION A:
--   START TRANSACTION;
--   SELECT *
--   FROM StudentEnrollments
--   WHERE enrollment_id = 1
--   FOR UPDATE;
--
-- Keep Session A's transaction open.
--
-- SESSION B (in a second MySQL connection):
--   START TRANSACTION;
--   UPDATE StudentEnrollments
--   SET enrollment_date = enrollment_date
--   WHERE enrollment_id = 1;
--
-- Session B waits because Session A holds the row lock.
--
-- Back in SESSION A:
--   COMMIT;
--
-- The waiting UPDATE in Session B can now finish. Then run:
--   COMMIT;
--
-- The no-op UPDATE is intentional: it demonstrates the lock
-- without changing the sample enrollment date.

-- PART 5: Final verification
SELECT *
FROM StudentEnrollments
ORDER BY enrollment_id;
