-- This query retrieves the complete management chain for a specific employee
-- It uses a recursive CTE to traverse the entire management hierarchy
-- This provides visibility into the organizational structure
-- It shows all managers in the approval chain for an employee

USE memory.default;

WITH RECURSIVE management_chain AS (
    -- Base case: the employee's direct manager
    -- Start with the immediate supervisor
    SELECT
        e.employee_id,
        e.first_name,
        e.last_name,
        e.manager_id,
        1 as level
    FROM EMPLOYEE e
    WHERE e.employee_id = 1   -- We can replace with the employee ID based on which we want to check!

    UNION ALL

    -- Recursive case: continue up the management chain
    -- For each manager, find their manager, and so on
    -- This builds the complete approval hierarchy
    SELECT
        m.employee_id,
        m.first_name,
        m.last_name,
        m.manager_id,
        mc.level + 1
    FROM EMPLOYEE m
    JOIN management_chain mc ON m.employee_id = mc.manager_id
)
SELECT
    employee_id,
    first_name,
    last_name,
    level
FROM management_chain
ORDER BY level;