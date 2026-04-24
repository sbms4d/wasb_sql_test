USE memory.default;

WITH employee_totals AS (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM expense
    GROUP BY employee_id
)
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.manager_id,
    m.first_name || ' ' || m.last_name AS manager_name,
    t.total_expensed_amount
FROM employee_totals t
JOIN employee e ON e.employee_id = t.employee_id
LEFT JOIN employee m ON m.employee_id = e.manager_id
WHERE t.total_expensed_amount > 1000
ORDER BY t.total_expensed_amount DESC;
