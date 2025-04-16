USE memory.default;

-- This query reports employees whose total expensed_amount exceeds 1000.
-- The expensed_amount is computed as unit_price * quantity for each expense.
-- We join the EXPENSE and EMPLOYEE tables and also fetch the manager's name via a self-join.
SELECT
  e.employee_id,
  CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
  e.manager_id,
  CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
  SUM(exp.unit_price * exp.quantity) AS total_expensed_amount
FROM EXPENSE exp
JOIN EMPLOYEE e ON exp.employee_id = e.employee_id
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
GROUP BY 
  e.employee_id, e.first_name, e.last_name, e.manager_id, m.first_name, m.last_name
HAVING SUM(exp.unit_price * exp.quantity) > 1000
ORDER BY total_expensed_amount DESC;

-- Comment: This query aggregates all expenses per employee and filters out those who expensed more than 1000.
