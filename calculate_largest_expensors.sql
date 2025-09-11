WITH 
employee_expenses AS 
(
	SELECT employee_id, unit_price * quantity AS expensed_amount
	FROM expense
),
total_expenses AS
(
	SELECT employee_id, SUM(expensed_amount) AS total_expensed_amount 
	FROM employee_expenses
	GROUP BY employee_id
),
employee_cte
AS
(
	SELECT employee_id, manager_id,  CONCAT(first_name, ' ', last_name) AS employee_name
	FROM employee
),

manager_cte
AS
(
	SELECT employee_id AS manager_id, CONCAT(first_name, ' ', last_name) AS manager_name
	FROM employee
)

SELECT te.employee_id, e.employee_name,  e.manager_id, m.manager_name, te.total_expensed_amount
FROM total_expenses AS te
LEFT JOIN employee_cte AS e 
ON e.employee_id = te.employee_id
LEFT JOIN manager_cte AS m 
ON m.manager_id = e.manager_id
WHERE total_expensed_amount > 1000;