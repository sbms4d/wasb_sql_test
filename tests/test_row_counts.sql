-- Expect at least 5 rows in employee table
SELECT
  'employee_count_ok'  AS test,
  COUNT(*) >= 5        AS pass
FROM employee
UNION ALL
SELECT 'expense_fk_ok',
       COUNT(*) = 0
FROM expense e
LEFT JOIN employee x ON e.employee_id = x.employee_id
WHERE x.employee_id IS NULL;
