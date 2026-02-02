USE memory.default;


-- Aggregate total expensed amount per employee

WITH total_expensed_amount AS (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed
    FROM expense
    GROUP BY employee_id
)

-- List employees whose total expenses exceed the threshold
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    tea.total_expensed,
    e.manager_id,
    m.first_name || ' ' || m.last_name AS manager_name
FROM total_expensed_amount tea
JOIN employee e
    ON e.employee_id = tea.employee_id
LEFT JOIN employee m
    ON e.manager_id = m.employee_id     -- manager information when available
WHERE tea.total_expensed > 1000         -- threshold
ORDER BY tea.total_expensed DESC;