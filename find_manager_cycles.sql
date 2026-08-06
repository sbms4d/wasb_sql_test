SET SESSION max_recursion_depth = 5;

WITH RECURSIVE manager_path (
    start_employee_id,
    manager_id,
    path
) AS (
    SELECT
        employee_id,
        manager_id,
        ARRAY[employee_id]
    FROM memory.default.employee

    UNION ALL

    SELECT
        manager_path.start_employee_id,
        manager.manager_id,
        manager_path.path || manager.employee_id
    FROM manager_path
    JOIN memory.default.employee AS manager
        ON manager.employee_id = manager_path.manager_id
    WHERE NOT contains(manager_path.path, manager.employee_id)
)
SELECT
    start_employee_id AS employee_id,
    path || start_employee_id AS loop
FROM manager_path
WHERE manager_id = start_employee_id
ORDER BY employee_id;
