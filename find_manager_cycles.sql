USE memory.default;

-- The source instruction's "exployee_id" is treated as an isolated typo:
-- employee_id is the CSV header and the name used by every downstream task.
-- Return one deterministic row per actual cycle member, not per employee whose
-- manager chain merely feeds into a cycle.
--
-- Trino expands recursive CTEs while planning. The supplied hierarchy's
-- longest non-repeating manager chain contains five employees, so constraining
-- this session to five recursive steps avoids compiling unused stages. Raise
-- the setting deliberately if this query is reused with a deeper hierarchy.
SET SESSION max_recursion_depth = 5;

WITH RECURSIVE manager_walk (
    start_employee_id,
    next_manager_id,
    path
) AS (
    SELECT
        employee_id,
        manager_id,
        ARRAY[employee_id]
    FROM employee

    UNION ALL

    SELECT
        manager_walk.start_employee_id,
        next_manager.manager_id,
        manager_walk.path || next_manager.employee_id
    FROM manager_walk
    JOIN employee AS next_manager
        ON next_manager.employee_id = manager_walk.next_manager_id
    -- Stop before revisiting any node. Cycle closure is detected below without
    -- allowing an unbounded recursive walk.
    WHERE NOT contains(manager_walk.path, next_manager.employee_id)
)
SELECT
    manager_walk.start_employee_id AS employee_id,
    manager_walk.path || manager_walk.start_employee_id AS loop
FROM manager_walk
-- A start employee is a cycle member only if its own walk closes back to it.
-- Feeders may encounter another repeated node but cannot satisfy this predicate.
WHERE manager_walk.next_manager_id = manager_walk.start_employee_id
ORDER BY employee_id;
