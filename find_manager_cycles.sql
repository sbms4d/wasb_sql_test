WITH RECURSIVE hierarchy(employee_id, manager_id, path) AS (
    -- Start with each employee
    SELECT 
        e.employee_id,
        e.manager_id,
        ARRAY[e.employee_id] AS path
    FROM employee e

    UNION ALL

    -- Walk upward in the manager chain
    SELECT 
        h.employee_id,
        e.manager_id,
        h.path || e.employee_id
    FROM hierarchy h
    JOIN employee e 
      ON h.manager_id = e.employee_id
    -- Prevent infinite loops: stop if employee already visited
    WHERE NOT contains(h.path, e.employee_id)
),


-- A cycle exists when manager_id points back into the path
cycles (employee_id,  path) AS (
    SELECT 
        employee_id,
        path
    FROM hierarchy
    WHERE CONTAINS(path, manager_id) 
)
SELECT 
    employee_id,
    array_join(path, ' -> ') AS loop_path
FROM cycles;
