-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- This query identifies cycles in the employee-manager hierarchy
WITH RECURSIVE manager_chain (employee_id, current_manager, path, depth, start_employee) AS (
    -- Start with each employee and their manager
    SELECT
        employee_id,
        manager_id AS current_manager,
        CAST(employee_id AS VARCHAR) AS path,
        1 AS depth,
        employee_id AS start_employee
    FROM EMPLOYEE
    WHERE manager_id IS NOT NULL
    
    UNION ALL
    
    -- Follow the management chain
    SELECT
        mc.employee_id,
        e.manager_id AS current_manager,
        CONCAT(mc.path, ',', CAST(e.employee_id AS VARCHAR)) AS path,
        mc.depth + 1,
        mc.start_employee
    FROM manager_chain mc
    JOIN EMPLOYEE e ON mc.current_manager = e.employee_id
    WHERE mc.depth < 10  -- Prevent infinite loops
      AND e.manager_id IS NOT NULL  -- Only continue if there's a next manager
      AND e.employee_id != mc.start_employee  -- Stop before we would revisit the starting employee
)

SELECT DISTINCT
    mc.start_employee AS employee_id,
    CONCAT(mc.path, ',', CAST(mc.current_manager AS VARCHAR)) AS cycle
FROM manager_chain mc
WHERE mc.current_manager = mc.start_employee  -- The current manager is the same as where we started
ORDER BY employee_id;

-- Show employee hierarchy for verification
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    e.manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM EMPLOYEE e
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;
