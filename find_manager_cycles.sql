-- Find employees involved in manager approval cycles.
--
-- The recursive query follows each employee's manager chain.
-- A cycle is detected when the next manager already exists
-- in the path.
--
-- Only employees actually participating in a cycle are returned.
-- Employees who merely report to a person in a cycle are excluded.

WITH RECURSIVE manager_chain (
    start_employee_id,
    current_employee_id,
    path
) AS (
    SELECT
        employee_id AS start_employee_id,
        manager_id AS current_employee_id,
        ARRAY[employee_id] AS path
    FROM employee
    WHERE manager_id IS NOT NULL

    UNION ALL

    SELECT
        mc.start_employee_id,
        e.manager_id,
        concat(mc.path, ARRAY[e.employee_id])
    FROM manager_chain mc
    JOIN employee e
        ON e.employee_id = mc.current_employee_id
    WHERE e.manager_id IS NOT NULL
      AND NOT contains(mc.path, e.employee_id)
)

SELECT DISTINCT
    current_employee_id AS employee_id,
    path AS manager_cycle
FROM manager_chain
WHERE contains(path, current_employee_id)
ORDER BY employee_id;