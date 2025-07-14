-- calculate_largest_expensors.sql

SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.manager_id,
    -- Use COALESCE to handle cases where an employee has no manager (manager_id is NULL)
    COALESCE(m.first_name || ' ' || m.last_name, 'No Manager') AS manager_name,
    total_expenses.total_expensed_amount
FROM
    memory.default.EMPLOYEE e
JOIN
    (
        -- Calculate the total expensed amount for each employee
        SELECT
            employee_id,
            SUM(unit_price * quantity) AS total_expensed_amount
        FROM
            memory.default.EXPENSE
        GROUP BY
            employee_id
        -- Filter for employees whose total expensed amount is greater than 1000
        HAVING
            SUM(unit_price * quantity) > 1000
    ) AS total_expenses
ON
    e.employee_id = total_expenses.employee_id
LEFT JOIN
    -- Join again with the EMPLOYEE table to get the manager's name.
    -- Use LEFT JOIN to include employees who do not have a manager (their manager_id is NULL).
    memory.default.EMPLOYEE m ON e.manager_id = m.employee_id
ORDER BY
    total_expenses.total_expensed_amount DESC;
