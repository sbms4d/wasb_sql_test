-- This query identifies cycles in the management hierarchy
-- A cycle occurs when an employee reports to someone who eventually reports back to them
-- These cycles can cause issues with expense approval workflows
-- This analysis helps identify organizational structure problems

USE memory.default;

WITH RECURSIVE manager_chain(employee_id, manager_id, path, depth) AS (
    -- Start with each employee and their direct manager
    -- Initialize the recursive traversal of the management hierarchy
    SELECT
        employee_id,
        manager_id,
        CAST(employee_id AS VARCHAR) as path,
        1 as depth
    FROM EMPLOYEE

    UNION ALL

    -- Continue traversing the management chain upward
    -- For each employee, examine their manager's manager, and so on
    -- This builds a complete path of the management chain
    SELECT
        e.employee_id,
        e.manager_id,
        mc.path || ',' || CAST(e.employee_id AS VARCHAR),
        mc.depth + 1
    FROM EMPLOYEE e
    JOIN manager_chain mc ON e.employee_id = mc.manager_id
    WHERE mc.depth < 10  -- Limit recursion depth to prevent infinite loops
    -- Maximum depth of 10 levels is sufficient for most organizational structures
)
-- Identify paths that contain the same employee more than once
-- This indicates a cycle in the management hierarchy
-- These cycles need to be addressed to ensure proper expense approval workflows
SELECT DISTINCT
    employee_id,
    path as cycle
FROM manager_chain
WHERE path LIKE '%,' || CAST(employee_id AS VARCHAR) || ',%'  -- Employee appears in middle of path
   OR path LIKE CAST(employee_id AS VARCHAR) || ',%'          -- Employee appears at start of path
   OR path LIKE '%,' || CAST(employee_id AS VARCHAR);         -- Employee appears at end of path
