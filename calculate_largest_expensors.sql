
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name, --transform name
    e.manager_id,
    m.first_name || ' ' || m.last_name AS manager_name, --transform name
    SUM(ex.unit_price * ex.quantity) AS total_expensed_amount  --calculate total expense
FROM employee e
INNER JOIN expenses ex ON e.employee_id = ex.employee_id
LEFT JOIN employee m ON e.manager_id = m.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.manager_id, m.first_name, m.last_name  
HAVING SUM(ex.unit_price * ex.quantity) > 1000 --filter "offenders" charging more than 1000
ORDER BY total_expensed_amount DESC;