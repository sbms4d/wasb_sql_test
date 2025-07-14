WITH RECURSIVE management_path AS (
SELECT
    employee_id,
    manager_id,
    ARRAY[employee_id] AS path,
    employee_id AS root_id
FROM employee

UNION ALL

SELECT
    e.employee_id,
    e.manager_id,
    mp.path || e.employee_id,
    mp.root_id
FROM employee e
JOIN management_path mp ON e.employee_id = mp.manager_id
WHERE NOT e.employee_id = ANY(mp.path) -- avoid infinite loops
)

SELECT
root_id AS employee_in_cycle,
array_to_string(path || root_id, ',') AS cycle_path
FROM management_path
WHERE manager_id = root_id -- cycle detected
ORDER BY root_id;