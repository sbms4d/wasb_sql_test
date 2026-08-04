SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name                           AS employee_name,
    e.manager_id,
    m.first_name || ' ' || m.last_name                           AS manager_name,
    CAST(SUM(ex.unit_price * ex.quantity) AS DECIMAL(12, 2))     AS total_expensed_amount
FROM memory.default.expense   AS ex
JOIN memory.default.employee  AS e  ON e.employee_id  = ex.employee_id
LEFT JOIN memory.default.employee AS m  ON m.employee_id  = e.manager_id
GROUP BY
    e.employee_id,
    e.first_name,
    e.last_name,
    e.manager_id,
    m.first_name,
    m.last_name
HAVING SUM(ex.unit_price * ex.quantity) > DECIMAL '1000.00'
ORDER BY
    total_expensed_amount DESC,
    e.employee_id ASC;
