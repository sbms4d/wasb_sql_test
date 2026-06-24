USE memory.default;

WITH RECURSIVE manager_path (start_id, manager_id, path, is_cycle) AS (
    SELECT 
        employee_id AS start_id,
        manager_id,
        ARRAY[employee_id] AS path,
        FALSE AS is_cycle
    FROM employee
    WHERE manager_id IS NOT NULL

    UNION ALL

    SELECT 
        mp.start_id,
        e.manager_id,
        mp.path || e.employee_id,
        CASE WHEN e.employee_id = mp.start_id THEN TRUE ELSE FALSE END
    FROM manager_path mp
    JOIN employee e ON mp.manager_id = e.employee_id
    WHERE NOT contains(mp.path, e.employee_id) OR e.employee_id = mp.start_id
)
SELECT 
    start_id AS employee_id, 
    path AS cycle_path
FROM manager_path
WHERE is_cycle = TRUE;