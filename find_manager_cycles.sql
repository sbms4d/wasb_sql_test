USE memory.default;

-- Example output shape:
-- employee_id | manager_cycle
-- ----------- | --------------------------------
-- 1           | 1 -> 4 -> 2 -> 1
-- 7           | 7 -> 6 -> 1 -> 4 -> 2 -> 1

WITH RECURSIVE manager_paths (
    start_employee_id,
    current_employee_id,
    next_manager_id,
    path
) AS (
    SELECT
        employee_id,
        employee_id,
        manager_id,
        ARRAY[employee_id]
    FROM employee

    UNION ALL

    SELECT
        mp.start_employee_id,
        e.employee_id,
        e.manager_id,
        concat(mp.path, ARRAY[e.employee_id])
    FROM manager_paths mp
    JOIN employee e
        ON e.employee_id = mp.next_manager_id
    WHERE mp.next_manager_id IS NOT NULL
        AND cardinality(mp.path) <= 50 -- Hard stop for messy hierarchy data.
      AND NOT contains(mp.path, e.employee_id)
),
cycle_hits AS (
    SELECT
        start_employee_id AS employee_id,
        concat(path, ARRAY[next_manager_id]) AS cycle_path
    FROM manager_paths
    WHERE next_manager_id IS NOT NULL
      AND contains(path, next_manager_id)
)
SELECT DISTINCT
    employee_id,
    array_join(cycle_path, ' -> ') AS manager_cycle
FROM cycle_hits
ORDER BY employee_id;
