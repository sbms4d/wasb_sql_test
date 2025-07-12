-- find_manager_cycles.sql

-- Query to detect direct self-loops: an employee is their own manager.
SELECT
    e.employee_id AS employee_in_loop,
    ARRAY[e.employee_id] AS loop_path -- The loop consists only of this employee
FROM
    memory.default.EMPLOYEE e
WHERE
    e.employee_id = e.manager_id
    AND e.manager_id IS NOT NULL -- Exclude employees with no manager (CEO) from being considered a self-loop

UNION ALL

-- Query to detect two-person loops: Employee A manages B, and B manages A.
SELECT
    e1.employee_id AS employee_in_loop,
    -- Create an arbitrary representation of the loop
    ARRAY_SORT(ARRAY[e1.employee_id, e2.employee_id]) AS loop_path
FROM
    memory.default.EMPLOYEE e1
JOIN
    memory.default.EMPLOYEE e2 ON e1.manager_id = e2.employee_id
WHERE
    e2.manager_id = e1.employee_id
    AND e1.employee_id < e2.employee_id; -- This condition ensures each two-person loop is reported only once
                                        -- (e.g., (1,2) but not (2,1))
