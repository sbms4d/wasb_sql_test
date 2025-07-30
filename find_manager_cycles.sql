USE memory.default;

WITH RECURSIVE manager_cycle (employee_id, manager_id, path) AS (
    SELECT 
        employee_id,
        manager_id,
        ARRAY[employee_id] AS path
    FROM employee

    UNION ALL

    SELECT 
        mp.employee_id,
        e.manager_id,
        mp.path || e.employee_id
    FROM manager_cycle mp
    JOIN employee e ON mp.manager_id = e.employee_id
    WHERE NOT CONTAINS(mp.path, e.employee_id)
)
SELECT 
    employee_id,
    path || employee_id AS cycle_path
FROM manager_cycle
WHERE manager_id = employee_id;