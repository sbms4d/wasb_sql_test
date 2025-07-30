USE memory.default;

WITH largest_expensors AS (
    SELECT
        employee_id,
        SUM(unit_price * quantity) AS total_expensed_amount
    FROM expense
    GROUP BY employee_id
)
SELECT
    e.employee_id,
    CONCAT(first_name, ' ', last_name) AS employee_name,
    e.manager_id,
    (SELECT CONCAT(first_name, ' ', last_name) FROM employee WHERE employee_id = e.manager_id) AS manager_name,
    total_expensed_amount
FROM largest_expensors le
JOIN employee e
  ON e.employee_id = le.employee_id
WHERE total_expensed_amount > 1000
ORDER BY total_expensed_amount DESC;