WITH RECURSIVE manager_path (employee_id, path, visited) AS (
    SELECT
        employee_id,
        CAST(employee_id AS VARCHAR),
        ARRAY[employee_id]
    FROM employee

    UNION ALL

    SELECT
        e.employee_id,
        CONCAT(mp.path, ' → ', CAST(e.manager_id AS VARCHAR)),
        visited || e.manager_id
    FROM manager_path mp
    JOIN employee e ON e.employee_id = mp.visited[cardinality(mp.visited)]
    WHERE e.manager_id IS NOT NULL
      AND NOT contains(visited, e.manager_id)
)

SELECT
    visited[1] AS employee_id,
    path AS cycle_path
FROM manager_path
JOIN employee e ON e.employee_id = visited[cardinality(visited)]
WHERE e.manager_id = visited[1];
