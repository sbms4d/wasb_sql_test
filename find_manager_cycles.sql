USE memory.default;

-- Detect cycles in employee-manager relationships
-- For example, if A manages B, B manages C, and C manages A — that's a cycle.

-- Recursive CTE to trace employee → manager chains
WITH RECURSIVE employee_chain(employee_id, manager_id, path) AS (
  -- Anchor member: start with each employee
  -- Start with each employee and initialize their path with just their own ID
  SELECT
    employee_id,
    manager_id,
    ARRAY[employee_id] AS path
  FROM employee

  UNION ALL

  -- Recursive member:
  -- Follow the manager chain: for each employee in the current path, look up their manager.
  -- Extend the path by appending the manager's ID.
  -- Stop recursion if the manager is already in the path to prevent infinite loops.
  SELECT
    ec.employee_id,                                     -- original employee we're tracing
    e.manager_id,                                       -- next manager in the chain
    ec.path || ARRAY[e.employee_id] AS path             -- append this manager to the path
  FROM employee_chain ec
  JOIN employee e ON ec.manager_id = e.employee_id
  WHERE NOT contains(ec.path, e.employee_id) -- avoid revisiting same node unless it's a cycle
),

-- Identify cycles:
-- A cycle occurs if the path already includes the current manager.
-- This indicates someone in the chain is eventually managing one of their managers.
cycles(employee_id, path, manager_id) AS (
  SELECT
    employee_id,
    path,
    manager_id
  FROM employee_chain ec
  WHERE contains(path, manager_id) -- check for cycle condition
)

-- Return the employee and the full path of IDs involved in the loop
SELECT
  employee_id,
  array_join(path, ',') AS loop
FROM cycles
ORDER BY employee_id;
