USE memory.default;

-- This query attempts to detect cycles in the manager relationships (i.e., employees approving each other's expenses).
-- We use a recursive Common Table Expression (CTE) to build paths from each employee up the management chain.
-- The resulting path is returned as a comma-separated list of employee_ids indicating the cycle.
WITH RECURSIVE manager_paths(employee_id, manager_id, path) AS (
  -- Base step: start with each employee
  SELECT 
    employee_id,
    manager_id,
    CAST(employee_id AS VARCHAR) AS path
  FROM EMPLOYEE
  UNION ALL
  -- Recursive step: join with EMPLOYEE to follow the manager chain
  SELECT 
    mp.employee_id,
    e.manager_id,
    CONCAT(mp.path, ',', CAST(e.manager_id AS VARCHAR))
  FROM manager_paths mp
  JOIN EMPLOYEE e ON mp.manager_id = e.employee_id
  -- Prevent cycles from repeating nodes in the path
  WHERE strpos(mp.path, CAST(e.manager_id AS VARCHAR)) = 0
)
-- Select paths where the cycle is closed; for instance, where the current manager_id appears in the path.
SELECT 
  employee_id,
  path AS manager_cycle
FROM manager_paths
WHERE strpos(path, CAST(manager_id AS VARCHAR)) > 0;

-- Comment: This recursive CTE builds the chain and then filters for cycles.
