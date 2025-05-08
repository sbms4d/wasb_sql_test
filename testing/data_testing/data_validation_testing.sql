-- ===============================
-- VALIDATION TESTS
-- ===============================

USE memory.default;

-- Null tests for key columns:
SELECT 
  COUNT(*) AS total_rows,
  SUM(CASE WHEN employee_id IS NULL THEN 1 ELSE 0 END) AS null_count,
  CAST(SUM(CASE WHEN employee_id IS NULL THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*) AS null_percentage
FROM EXPENSE;

SELECT 
  COUNT(*) AS total_rows,
  SUM(CASE WHEN employee_id IS NULL THEN 1 ELSE 0 END) AS null_count,
  CAST(SUM(CASE WHEN employee_id IS NULL THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*) AS null_percentage
FROM EMPLOYEE;

SELECT 
  COUNT(*) AS total_rows,
  SUM(CASE WHEN supplier_id IS NULL THEN 1 ELSE 0 END) AS null_count,
  CAST(SUM(CASE WHEN supplier_id IS NULL THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*) AS null_percentage
FROM SUPPLIER;

SELECT 
  COUNT(*) AS total_rows,
  SUM(CASE WHEN supplier_id IS NULL THEN 1 ELSE 0 END) AS null_count,
  CAST(SUM(CASE WHEN supplier_id IS NULL THEN 1 ELSE 0 END) AS DOUBLE) / COUNT(*) AS null_percentage
FROM INVOICE;

-- Duplication tests for Key columns:
SELECT
    employee_id
    , COUNT(*) 
FROM EMPLOYEE
GROUP BY employee_id 
HAVING COUNT(*) > 1;

SELECT
    supplier_id
    , COUNT(*)
FROM SUPPLIER
GROUP BY supplier_id 
HAVING COUNT(*) > 1;