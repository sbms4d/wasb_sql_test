-- This query identifies employees who have exceeded the spending threshold
-- It calculates total expenses for each employee and compares against the limit
-- The results include the employee's manager for approval chain visibility
-- This analysis helps identify potential policy violations

USE memory.default;

WITH employee_expenses AS (
    -- Calculate total expenses for each employee
    -- Multiply unit price by quantity to get the total amount for each expense
    -- Group by employee to get their total spending
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_spent
    FROM EXPENSE
    GROUP BY employee_id
)
-- Join with employee data to get names and manager information
-- Filter for employees who exceeded the spending threshold
-- Order results by total amount spent in descending order
SELECT
    ee.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    ee.total_spent AS total_expensed_amount
FROM employee_expenses ee
JOIN EMPLOYEE e ON ee.employee_id = e.employee_id
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
WHERE ee.total_spent > 1000
ORDER BY ee.total_spent DESC;
