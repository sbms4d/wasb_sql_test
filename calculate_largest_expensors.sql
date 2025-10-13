USE memory.default;

/*
First we need to find all expenses and to do that, we are selecting from "EXPENSE" table. After than, we need to join
it to "EMPLOYEE" table and finally to "EMPLOYEE" table again to get actual employess and their managers. After that, it's just
a matter of a simple sum and filter.

We use HAVING instead of WHERE because of SQL order of operations as HAVING is being evaluated after the actual aggreation, while
WHERE is evaluated before aggregation.
*/
SELECT 
    employee.employee_id,
    CONCAT(employee.first_name, ' ', employee.last_name) AS employee_name,
	manager.manager_id,
	CONCAT(manager.first_name, ' ', manager.last_name) AS manager_name,
	SUM(expense.unit_price * expense.quantity) AS total_expensed_amount
FROM
    EXPENSE expense
LEFT JOIN
    EMPLOYEE employee
        ON expense.employee_id = employee.employee_id
LEFT JOIN
    EMPLOYEE manager
        ON manager.employee_id = employee.manager_id
GROUP BY
    employee.employee_id,
    CONCAT(employee.first_name, ' ', employee.last_name),
	manager.manager_id,
	CONCAT(manager.first_name, ' ', manager.last_name)
HAVING
    SUM(expense.unit_price * expense.quantity) > 1000
ORDER BY
    SUM(expense.unit_price * expense.quantity) DESC;