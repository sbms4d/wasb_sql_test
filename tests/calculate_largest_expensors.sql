SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.manager_id,
    SUM(.unit_price * x.quantity) AS total_expensed_amount
FROM EMPLOYEE e
INNER JOIN EXPENSE x ON e.employee_id = x.employee_id
GROUP BY 1,2,3
HAVING SUM(x.unit_price * x.quantity) > 1000
ORDER BY 4 DESC;
