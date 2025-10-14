-- Find cycles in employee-manager relationships
-- Detects circular approval chains where employees approve each other's expenses

WITH RECURSIVE manager_chain (employee_id, manager_id, chain, start_employee, depth) AS (
    SELECT 
        employee_id,
        manager_id,
        CAST(employee_id AS VARCHAR),
        employee_id,
        1
    FROM memory.default.EMPLOYEE
    WHERE manager_id IS NOT NULL
    
    UNION ALL
    
    SELECT 
        e.employee_id,
        e.manager_id,
        mc.chain || ',' || CAST(e.employee_id AS VARCHAR),
        mc.start_employee,
        mc.depth + 1
    FROM memory.default.EMPLOYEE e
    INNER JOIN manager_chain mc ON e.employee_id = mc.manager_id
    WHERE e.manager_id IS NOT NULL
        AND mc.depth < 20
        AND POSITION(CAST(e.employee_id AS VARCHAR) IN mc.chain) = 0
)
SELECT DISTINCT
    start_employee as employee_id,
    chain || ',' || CAST(manager_id AS VARCHAR) as cycle
FROM manager_chain
WHERE manager_id = start_employee
ORDER BY employee_id;
