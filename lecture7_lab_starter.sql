-- ============================================================
-- Lecture 7 Lab, Part B: starter file
-- Load lecture7_db.sql first, then open:  psql -d lecture7
-- Write your own queries under each task. Before you run a
-- query, write your prediction on the lab sheet.
-- ============================================================

-- ===== Setup: run this once at the start =====
SET max_parallel_workers_per_gather = 0;
SET work_mem = '4MB';
DROP INDEX IF EXISTS i_fact_student;

-- ===== B1: total units per college code =====
-- Join fact_enrollment to dim_college. Show the plan with
-- EXPLAIN (ANALYZE, COSTS OFF).
-- Write your query here:
SELECT c.code, SUM(f.units) AS total_units
FROM fact_enrollment AS f
JOIN dim_college AS c ON c.college_key = f.college_key
GROUP BY c.code
ORDER BY c.code;

EXPLAIN (ANALYZE, COSTS OFF)
SELECT c.code, SUM(f.units) AS total_units
FROM fact_enrollment AS f
JOIN dim_college AS c ON c.college_key = f.college_key
GROUP BY c.code
ORDER BY c.code;

-- ===== B2: prove your Part A Task 4 answer =====
-- Count the rows of fact_enrollment joined to dim_student.
-- Show the plan with page counts: EXPLAIN (ANALYZE, BUFFERS).
-- Write your query here:
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

-- ===== B3: make Postgres use each join method =====
-- Allowed settings:  SET enable_hashjoin = off;
--                    SET enable_mergejoin = off;
--                    RESET enable_hashjoin;  RESET enable_mergejoin;
-- For the nested loop, add  WHERE f.enrollment_id <= 2000
-- (the full table would run for minutes).
-- Write your queries here:
-- Hash join
SET enable_nestloop = off;
SET enable_mergejoin = off;
RESET enable_hashjoin;
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

-- Merge join
RESET enable_nestloop;
SET enable_hashjoin = off;
SET enable_nestloop = off;
RESET enable_mergejoin;
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

-- Nested loop with the prescribed filter
RESET enable_hashjoin;
RESET enable_mergejoin;
SET enable_hashjoin = off;
SET enable_mergejoin = off;
RESET enable_nestloop;
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key
WHERE f.enrollment_id <= 2000;

-- Same filter with normal settings
RESET enable_nestloop;
RESET enable_hashjoin;
RESET enable_mergejoin;
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key
WHERE f.enrollment_id <= 2000;

-- ===== B4: memory hunt, hash join =====
-- Try work_mem = '64kB', '256kB', '512kB', '1MB', '2MB'
-- on your B2 join. Record Batches for each.
-- Write your queries here:
SET work_mem = '64kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

SET work_mem = '256kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

SET work_mem = '512kB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

SET work_mem = '1MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

SET work_mem = '2MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key;

-- ===== B5: memory hunt, sort =====
-- Sort every fact_enrollment row by student_key.
-- Try work_mem = '4MB', '8MB', '16MB', '32MB', '64MB'.
-- Record the Sort Method line for each.
-- Write your queries here:
SET work_mem = '4MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT student_key
FROM fact_enrollment
ORDER BY student_key;

SET work_mem = '8MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT student_key
FROM fact_enrollment
ORDER BY student_key;

SET work_mem = '16MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT student_key
FROM fact_enrollment
ORDER BY student_key;

SET work_mem = '32MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT student_key
FROM fact_enrollment
ORDER BY student_key;

SET work_mem = '64MB';
EXPLAIN (ANALYZE, BUFFERS)
SELECT student_key
FROM fact_enrollment
ORDER BY student_key;

-- Put memory back when you are done:
SET work_mem = '4MB';

-- ===== B6: total units per year level =====
-- One row per year level, ordered by year level.
-- Run it once to see the answer, once with EXPLAIN (ANALYZE, BUFFERS).
-- Write your queries here:
SELECT s.year_level, SUM(f.units) AS total_units
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key
GROUP BY s.year_level
ORDER BY s.year_level;

EXPLAIN (ANALYZE, BUFFERS)
SELECT s.year_level, SUM(f.units) AS total_units
FROM fact_enrollment AS f
JOIN dim_student AS s ON s.student_key = f.student_key
GROUP BY s.year_level
ORDER BY s.year_level;

-- ===== B7: your own student =====
-- Use the last 4 digits of your student number as student_key
-- (if it is 0, use 1). Run your query before and after:
--   CREATE INDEX i_fact_student ON fact_enrollment (student_key);
-- Then remove the index:  DROP INDEX i_fact_student;
-- Write your queries here:

-- My student number is 2024200888.
-- The last four digits are 0888, stored numerically as student_key 888.
\set student_key 888

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM fact_enrollment
WHERE student_key = :student_key;

CREATE INDEX i_fact_student ON fact_enrollment (student_key);

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM fact_enrollment
WHERE student_key = :student_key;

DROP INDEX i_fact_student;
