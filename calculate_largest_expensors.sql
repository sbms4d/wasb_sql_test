USE memory.default;

-- Build per-employee totals from line-item expenses.
WITH expense_totals AS (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM expense
    GROUP BY employee_id
)
SELECT
    emp.employee_id,
    concat(emp.first_name, ' ', emp.last_name) AS employee_name,
    emp.manager_id,
    concat(mgr.first_name, ' ', mgr.last_name) AS manager_name,
    CAST(t.total_expensed_amount AS DECIMAL(12, 2)) AS total_expensed_amount
FROM expense_totals t
JOIN employee emp
    ON emp.employee_id = t.employee_id
LEFT JOIN employee mgr
    ON mgr.employee_id = emp.manager_id
WHERE t.total_expensed_amount > 1000
ORDER BY total_expensed_amount DESC, emp.employee_id;
