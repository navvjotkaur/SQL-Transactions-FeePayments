# Student Enrollment & Fee Payment Management System

A MySQL project that models student course enrollments and fee payments, then uses SQL queries to analyze enrollment activity and payment status.

## Project overview

The project uses three related tables:

- **StudentEnrollments** — student names, course IDs, and enrollment dates.
- **Courses** — course names, departments, and course fees.
- **FeePayments** — payment amounts, dates, and payment status.

The sample dataset is fictional and is intended for learning and demonstration.

## Repository files

| File | Purpose |
|---|---|
| `StudentEnrollment_FeePayments_Project.sql` | Main, reproducible project script. Creates the tables, loads sample data, and runs the analysis queries. |
| `StudentEnrollments_Transactions.sql` | Separate examples for duplicate prevention, COMMIT, ROLLBACK, and row locking with two MySQL sessions. |

**Recommended starting point:** Run `StudentEnrollment_FeePayments_Project.sql`. It is the main project file and contains the database setup and analysis.

## SQL concepts demonstrated

- Database and table creation
- Primary keys, unique constraints, foreign keys, and check constraints
- INSERT and SELECT statements
- WHERE conditions and ORDER BY sorting
- Aggregate functions: COUNT, SUM, AVG, MIN, and MAX
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- Subqueries and NOT EXISTS
- Fee-payment summaries and outstanding balance calculations
- Transactions, COMMIT, ROLLBACK, and row locking

## Requirements

- MySQL 8.0 or later (developed for MySQL 8.4)
- A MySQL client such as the command-line client or MySQL Workbench

## How to run

1. Download `StudentEnrollment_FeePayments_Project.sql` from this repository.
2. Start the MySQL server and open the MySQL client.
3. Execute the downloaded script using the MySQL `SOURCE` command, with the full path to the downloaded file. For example:

   ```sql
   SOURCE /absolute/path/to/StudentEnrollment_FeePayments_Project.sql;
   ```

The script creates or selects the `student_enrollment_db` database. It does not drop existing tables. Its sample inserts use duplicate-key handling so the sample data can be loaded again without adding duplicate rows.

To try the transaction examples, run `StudentEnrollments_Transactions.sql` after the main project script. The row-locking exercise is documented for two separate MySQL sessions.

## Example analyses

The queries answer questions such as:

- How many students are enrolled in each course?
- Which courses have at least three enrollments?
- Which enrollments have no payment record?
- How much has been paid by payment status and department?
- What is the remaining fee balance for each enrollment?
- Which payments or courses are above the average amount?

## Notes

- All names, enrollment records, and fee amounts are fictional sample data.
- The project is written for MySQL.
- Row-locking behavior must be tested using two separate MySQL sessions; running both sessions in one connection does not demonstrate concurrency.

## Author

Navjot Kaur

## Test status

The main project script has been run locally with **MySQL 8.4.13**. The final department summary returned:

| Department | Enrollments | Total paid |
|---|---:|---:|
| CSE | 9 | 115000.00 |
| IT | 0 | 0.00 |

The sample dataset intentionally includes an IT course with no enrollments and one enrollment with no payment record so the `NOT EXISTS` and `LEFT JOIN` examples return meaningful results.
