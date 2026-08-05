-- Detect manager approval cycles using recursive CTE traversal.
-- Each traversal starts from one employee and follows manager_id links,
-- recording visited nodes to prevent infinite recursion.
-- A cycle is detected when the next step would revisit a node already in the path.
-- Only the traversal starting from the minimum employee_id in the cycle is kept
-- each cycle is reported exactly once.
WITH RECURSIVE manager_chain (start_id, current_id, next_id, visited) AS (
    -- Base: begin a separate traversal from every employee that has a manager.
    SELECT
        employee_id        AS start_id,
        employee_id        AS current_id,
        manager_id         AS next_id,
        ARRAY[employee_id] AS visited
    FROM memory.default.employee
    WHERE manager_id IS NOT NULL

    UNION ALL

    -- Recursive: advance one step along the manager chain, stopping before
    -- revisiting any node already in the visited array.
    SELECT
        mc.start_id,
        mc.next_id                      AS current_id,
        e.manager_id                    AS next_id,
        mc.visited || ARRAY[mc.next_id] AS visited
    FROM manager_chain AS mc
    JOIN memory.default.employee AS e ON e.employee_id = mc.next_id
    WHERE mc.next_id IS NOT NULL
      AND NOT contains(mc.visited, mc.next_id)
),
canonical_cycle (cycle_members, cycle_string) AS (
    -- Rows where the chain has returned to its own start_id complete a full cycle.
    -- array_min(visited) = start_id ensures each cycle is represented only once,
    -- anchored to its smallest member.
    SELECT
        visited                     AS cycle_members,
        array_join(visited, ' -> ') AS cycle_string
    FROM manager_chain
    WHERE next_id IS NOT NULL
      AND next_id = start_id
      AND start_id = array_min(visited)
)
SELECT
    member       AS employee_id,
    cycle_string AS cycle
FROM canonical_cycle
CROSS JOIN UNNEST(cycle_members) AS t(member)
ORDER BY employee_id;
