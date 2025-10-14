-- Report employees who have expensed more than 1000
-- Shows employee details, their manager, and total expenses in descending order

SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name as employee_name,
    e.manager_id,
    m.first_name || ' ' || m.last_name as manager_name,
    SUM(ex.unit_price * ex.quantity) as total_expensed_amount
FROM memory.default.EMPLOYEE e
INNER JOIN memory.default.EXPENSE ex ON e.employee_id = ex.employee_id
LEFT JOIN memory.default.EMPLOYEE m ON e.manager_id = m.employee_id
GROUP BY 
    e.employee_id, 
    e.first_name, 
    e.last_name, 
    e.manager_id,
    m.first_name,
    m.last_name
HAVING SUM(ex.unit_price * ex.quantity) > 1000
ORDER BY total_expensed_amount DESC;
