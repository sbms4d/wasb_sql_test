USE memory.default;

-- NOTE: employee table must be created first (see create_employees.sql)
-- Find cycles in the manager approval hierarchy using recursive CTE
-- A cycle exists when an employee appears as their own ancestor in the manager chain
-- Results show each employee in a cycle and the full cycle chain as comma-separated employee_ids
WITH RECURSIVE manager_chain(start_id, manager_id, chain, depth) AS (
    -- Base case: start traversal from each employee
    SELECT
        employee_id AS start_id,
        manager_id,
        CAST(employee_id AS VARCHAR) AS chain,
        1 AS depth
    FROM employee

    UNION ALL

    -- Recursive case: follow manager chain upward
    -- Stop if employee already appears in chain (cycle detected) or depth limit reached
    SELECT
        mc.start_id,
        e.manager_id,
        mc.chain || ',' || CAST(e.employee_id AS VARCHAR),
        mc.depth + 1
    FROM manager_chain mc
    INNER JOIN employee e ON e.employee_id = mc.manager_id
    WHERE mc.depth < 10
      AND POSITION(CAST(e.employee_id AS VARCHAR) IN mc.chain) = 0
)
-- Return only employees where traversal loops back to the start
SELECT
    start_id AS employee_id,
    chain
FROM manager_chain
WHERE manager_id = start_id;