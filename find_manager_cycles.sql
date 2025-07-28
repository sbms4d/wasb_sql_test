-- Find management cycles using recursive CTE
WITH RECURSIVE managament_chain (employee_id, manager_id, chain) AS (
    -- Entry point: select all employees with their direct managers
    SELECT
        employee_id,
        manager_id,
        ARRAY[employee_id, manager_id] AS chain
    FROM memory.default.employee

    UNION ALL
    -- Recursive point: follow the chain of managers
    SELECT
        mc.employee_id, -- Root employee_id
        e.manager_id, -- Get next manager in chain
        array_union(mc.chain, ARRAY[e.manager_id]) AS chain -- Build chain array
    FROM managament_chain AS mc
    INNER JOIN memory.default.employee AS e
        ON mc.manager_id = e.employee_id
    WHERE NOT contains(mc.chain, e.manager_id) -- Prevent overlapping cycles
),

max_chain (employee_id, chain, max_size_chain) AS (
    SELECT
        employee_id,
        chain,
        max(cardinality(chain)) -- Get max size of the chain
            OVER (PARTITION BY employee_id)
            AS max_size_chain
    FROM managament_chain
)

SELECT
    employee_id,
    chain
FROM max_chain
WHERE cardinality(chain) = max_size_chain; -- Select only records with full chain
