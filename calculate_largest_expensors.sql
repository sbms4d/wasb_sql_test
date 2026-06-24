USE memory.default;

SELECT 
    e.employee_id,
    (e.first_name || ' ' || e.last_name) AS employee_name,
    e.manager_id,
    (m.first_name || ' ' || m.last_name) AS manager_name,
    SUM(exp.unit_price * exp.quantity) AS total_expensed_amount
FROM expense exp
JOIN employee e ON exp.employee_id = e.employee_id
LEFT JOIN employee m ON e.manager_id = m.employee_id
GROUP BY 
    e.employee_id, e.first_name, e.last_name, e.manager_id, m.first_name, m.last_name
HAVING SUM(exp.unit_price * exp.quantity) > 1000
ORDER BY total_expensed_amount DESC;