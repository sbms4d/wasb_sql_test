-- calculate_largest_expensors.sql
USE memory.default;

WITH expensed AS (
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name AS employee_name,
        e.manager_id,
        (SELECT m.first_name || ' ' || m.last_name
         FROM employee m WHERE m.employee_id = e.manager_id) AS manager_name,
        SUM(ex.unit_price * ex.quantity) AS total_expensed_amount
    FROM employee e
    JOIN expense  ex ON ex.employee_id = e.employee_id
    GROUP BY e.employee_id, e.first_name, e.last_name, e.manager_id
)
SELECT employee_id,
       employee_name,
       manager_id,
       manager_name,
       total_expensed_amount
FROM   expensed
WHERE  total_expensed_amount > 1000
ORDER  BY total_expensed_amount DESC;
