WITH expense_total AS (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM memory.default.expense
    GROUP BY employee_id
)
SELECT
    employee.employee_id,
    employee.first_name || ' ' || employee.last_name AS employee_name,
    employee.manager_id,
    manager.first_name || ' ' || manager.last_name AS manager_name,
    expense_total.total_expensed_amount
FROM expense_total
JOIN memory.default.employee AS employee
    ON employee.employee_id = expense_total.employee_id
JOIN memory.default.employee AS manager
    ON manager.employee_id = employee.manager_id
WHERE expense_total.total_expensed_amount > DECIMAL '1000.00'
ORDER BY
    expense_total.total_expensed_amount DESC,
    employee.employee_id;
