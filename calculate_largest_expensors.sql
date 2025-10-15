USE memory.default;

-- Find employees who have expensed more than 1000 worth of items
-- Report includes employee and manager names, plus the total amount they expensed.

SELECT
  e.employee_id,
  concat(e.first_name, ' ', e.last_name) AS employee_name,                                 -- Full name of the employee: first + last
  e.manager_id,                                                                            -- ID of their direct manager
  concat(m.first_name, ' ', m.last_name) AS manager_name,                                  -- Full name of the manager (using LEFT JOIN because some employees might not have a manager)
  SUM(exp.unit_price * exp.quantity) AS total_expensed_amount                              -- Total expensed amount: unit price * quantity per expense, summed per employee
FROM employee e
JOIN expense exp ON e.employee_id = exp.employee_id                                        -- Joining
LEFT JOIN employee m ON e.manager_id = m.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.manager_id, m.first_name, m.last_name  -- Group by everything that appears in SELECT (Trino requires this)
HAVING SUM(exp.unit_price * exp.quantity) > 1000                                            -- Only include employees who have expensed more than 1000 total
ORDER BY total_expensed_amount DESC;
