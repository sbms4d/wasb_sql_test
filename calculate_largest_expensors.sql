USE memory.default;

WITH employee_expenses AS (
    SELECT
        e.employee_id,
        concat(e.first_name, ' ', e.last_name) AS employee_name,
        e.manager_id,
        concat(m.first_name, ' ', m.last_name) AS manager_name,
        CAST(SUM(x.unit_price * x.quantity) AS DECIMAL(8, 2)) AS total_expensed_amount
    FROM expense x
    JOIN employee e
        ON x.employee_id = e.employee_id
    LEFT JOIN employee m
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
WHERE total_expensed_amount > CAST(1000.00 AS DECIMAL(8, 2))
ORDER BY total_expensed_amount DESC;