-- ==================================
-- QUERY TESTING: manager_cycles
-- ==================================

USE memory.default;

-- Validate list has the manager in it and has proper format
SELECT
    'Employee ID List Format Test' AS test_name,
    manager_id,
    employee_id_list,
    -- Verify list contains the manager_id (indicating cycle)
    CASE WHEN position(CAST(manager_id AS VARCHAR) IN employee_id_list) > 0 THEN 'PASS' ELSE 'FAIL' END AS contains_self,
    -- Check for semicolons indicating proper concatenation
    CASE WHEN position(';' IN employee_id_list) > 0 THEN 'PASS' ELSE 'NEEDS REVIEW' END AS format_check
FROM manager_cycles;