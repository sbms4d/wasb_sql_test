-- ============================================================================
-- EMPLOYEE TABLE: Core staff directory with manager relationships
-- ============================================================================
-- Purpose: Load employee roster from source data
-- Columns: employee_id (PK), first_name, last_name, manager_id (FK)
--
-- Business logic:
--   - Every employee has a unique ID (primary key)
--   - manager_id links to another employee (manager relationship)
--   - TOP-LEVEL employees have NULL manager_id
--   - Used to build org hierarchy for approval chains and cycle detection
--
-- Edge cases handled:
--   - NULL manager_id for C-suite/top-level staff (valid)
--   - TINYINT for IDs ensures deterministic casting from source CSV
--
-- Data lineage:
--   Source: hr/employee_index.csv
--   Target: memory.default.employee (in-memory Presto table)

CREATE TABLE employee AS
SELECT 
  CAST(employee_id AS TINYINT) AS employee_id,
  first_name,
  last_name,
  CAST(manager_id AS TINYINT) AS manager_id
FROM memory.default.employee_source;

-- Verification query (optional, run separately if needed):
-- SELECT COUNT(*) AS total_employees, 
--        COUNT(DISTINCT manager_id) AS unique_managers,
--        COUNT(CASE WHEN manager_id IS NULL THEN 1 END) AS top_level_staff
-- FROM employee;
