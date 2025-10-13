WITH RECURSIVE manager_path(employee_id, manager_id, path) AS (
    SELECT
        employee_id,
        manager_id,
        ARRAY[employee_id] AS path
    FROM memory.default.employee

    UNION ALL

    SELECT
        e.employee_id,
        m.manager_id,
        path || m.manager_id
    FROM manager_path e
    JOIN memory.default.employee m
        ON e.manager_id = m.employee_id
    WHERE m.manager_id IS NOT NULL
      AND NOT contains(e.path, m.manager_id)
)
SELECT
    employee_id,
    path
FROM manager_path
WHERE contains(path, manager_id);
