-- ============================================================================
-- MANAGER CYCLE DETECTION: Identify circular approval chains
-- ============================================================================
-- Purpose: Find employees trapped in approval loops
-- Problem: If A manages B, B manages C, and C manages A → circular chain blocks approvals
-- Solution: Recursive CTE traverses manager hierarchy and detects loops
--
-- Output: employee_id and the complete cycle path (comma-separated)
-- Example: Employee 1 in cycle [1,2,3,1] appears as: (1, "1,2,3,1")
--
-- Algorithm:
--   1. BASE CASE: Start with each employee + their direct manager
--   2. RECURSIVE CASE: Follow manager's manager, building path as we go
--   3. STOP CONDITIONS:
--      a) We revisit an employee already in path (indicates loop)
--      b) We hit max depth of 10 levels (prevent runaway recursion)
--      c) Manager is NULL (reached top of hierarchy)
--   4. DETECT CYCLE: Manager_id closes the loop (is in our path)
--
-- Example trace:
--   Employee 1: manager_id = 2
--   Employee 2: manager_id = 3
--   Employee 3: manager_id = 1  ← Points back to 1, so [1,2,3,1] is a cycle
--
-- Edge cases handled:
--   - Self-loop: employee_id = manager_id (caught immediately)
--   - Two-person loop: A manages B, B manages A (depth 2)
--   - Deep hierarchies with no cycle: A→B→C→D→NULL (returns no cycles)
--   - NULL manager (top-level staff): skipped in base case (WHERE manager_id IS NOT NULL)
--
-- Performance notes:
--   - Depth limit of 10 is conservative (most orgs < 8 levels)
--   - CONTAINS(array, value) is O(n) per check; alternatives: ARRAY_OVERLAPS, nested LIKE
--   - Recursive CTE suitable for <100 employees; larger datasets may need materialized path approach
--
-- Data lineage:
--   Source: memory.default.employee (created by create_employees.sql)
--   Output: Result set (not persisted; view-only)

WITH RECURSIVE manager_chain AS (
  -- BASE CASE: Each employee with their direct manager
  -- Path starts with just the employee; we'll append managers as we traverse
  SELECT 
    employee_id,
    manager_id,
    CAST(ARRAY[employee_id] AS ARRAY(TINYINT)) AS path,
    1 AS depth
  FROM employee
  WHERE manager_id IS NOT NULL  -- Skip top-level (no manager)

  UNION ALL

  -- RECURSIVE CASE: Follow manager's manager, extending the path
  -- e = current manager's employee record (to get their manager_id)
  -- mc = previous row in the recursion (current path and depth)
  SELECT 
    mc.employee_id,
    e.manager_id,
    mc.path || ARRAY[e.employee_id],  -- Append manager to path
    mc.depth + 1
  FROM manager_chain mc
  JOIN employee e ON mc.manager_id = e.employee_id
  WHERE 
    -- Stop if we've already seen this employee in our path (loop detected)
    NOT CONTAINS(mc.path, e.employee_id)
    -- Prevent infinite recursion; org hierarchies are typically <10 levels
    AND mc.depth < 10
),
cycles AS (
  -- Find rows where manager_id is already in the path (closes the loop)
  SELECT 
    mc.employee_id,
    mc.path || ARRAY[mc.manager_id] AS cycle_path  -- Append final manager to complete cycle
  FROM manager_chain mc
  WHERE 
    mc.manager_id IS NOT NULL
    AND CONTAINS(mc.path, mc.manager_id)  -- Manager is already in path → cycle!
)
SELECT 
  employee_id,
  ARRAY_JOIN(cycle_path, ',') AS loop  -- Format as "1,2,3,1" string
FROM cycles
ORDER BY employee_id;

-- Interpretation:
-- If query returns 0 rows: No cycles found (org structure is healthy)
-- If query returns rows: Each row is an employee in a cycle; loop column shows the full cycle
--
-- Remediation example:
-- If you see (2, "1,2,3,1"), fix by changing one person's manager:
-- UPDATE employee SET manager_id = NULL WHERE employee_id = 3;
-- Then re-run to confirm cycle is broken
