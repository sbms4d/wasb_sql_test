-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- Main query to identify employees who expensed more than 1000
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    SUM(exp.unit_price * exp.quantity) AS total_expensed_amount
FROM EMPLOYEE e
LEFT JOIN EXPENSE exp ON e.employee_id = exp.employee_id
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
GROUP BY 
    e.employee_id, 
    e.first_name, 
    e.last_name, 
    e.manager_id, 
    m.first_name, 
    m.last_name
HAVING SUM(exp.unit_price * exp.quantity) > 1000
ORDER BY total_expensed_amount DESC;

-- Verify expense calculations for all employees
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    COUNT(exp.employee_id) AS number_of_receipts,
    COALESCE(SUM(exp.unit_price * exp.quantity), 0) AS total_expensed_amount,
    CASE 
        WHEN COALESCE(SUM(exp.unit_price * exp.quantity), 0) > 1000 THEN 'EXCEEDS LIMIT'
        ELSE 'WITHIN LIMIT'
    END AS status
FROM EMPLOYEE e
LEFT JOIN EXPENSE exp ON e.employee_id = exp.employee_id
GROUP BY 
    e.employee_id, 
    e.first_name, 
    e.last_name
ORDER BY total_expensed_amount DESC;



-- Alternative implementation using Common Table Expression for clarity
-- This approach separates expense calculation from employee details
WITH EmployeeExpenses AS (
    -- Calculate total expenses for each employee
    SELECT 
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM EXPENSE
    GROUP BY employee_id
    HAVING SUM(unit_price * quantity) > 1000
)
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name,
    ee.total_expensed_amount
FROM EmployeeExpenses ee
JOIN EMPLOYEE e ON ee.employee_id = e.employee_id
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
ORDER BY ee.total_expensed_amount DESC;
