USE memory.default;

WITH employee_expenses AS (
SELECT
e.employee_id,
CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
e.manager_id,
CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
SUM(x.unit_price * x.quantity) AS total_expensed_amount
FROM EMPLOYEE e
JOIN EXPENSE x
ON e.employee_id = x.employee_id
LEFT JOIN EMPLOYEE m
ON e.manager_id = m.employee_id
GROUP BY
e.employee_id,
e.first_name,
e.last_name,
e.manager_id,
m.first_name,
m.last_name
)

SELECT
employee_id,
employee_name,
manager_id,
manager_name,
total_expensed_amount
FROM employee_expenses
WHERE total_expensed_amount > 1000
ORDER BY total_expensed_amount DESC;