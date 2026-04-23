USE memory.default;

-- NOTE: employee and expense tables must be created first
-- Aggregate first, then join to minimise rows being joined
-- Report employees who have expensed more than 1000 in total
-- LEFT JOIN on manager to handle employees without a manager (e.g. CEO)
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.manager_id,
    m.first_name || ' ' || m.last_name AS manager_name,
    ex.total_expensed_amount
FROM (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM expense
    GROUP BY employee_id
    HAVING SUM(unit_price * quantity) > 1000
) ex
INNER JOIN employee e ON e.employee_id = ex.employee_id
LEFT JOIN employee m ON m.employee_id = e.manager_id
ORDER BY ex.total_expensed_amount DESC;