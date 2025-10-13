USE memory.default;

-- We are using recursiveness here as this is a perfect use case
WITH RECURSIVE manager_loop (
    start_employee, 
    current_employee, 
    next_manager, 
    path
) AS (
    -- Anchor part of the query starts for every employee
    SELECT
        e.employee_id AS start_employee,
        e.employee_id AS current_employee,
        e.manager_id AS next_manager,
        ARRAY[e.employee_id] AS path
    FROM
        EMPLOYEE e

    UNION ALL

    -- Where recursiveness starts by following the manager chain
    SELECT
        ml.start_employee,
        e.employee_id AS current_employee,
        e.manager_id AS next_manager,
        ml.path || e.employee_id
    FROM
        manager_loop ml
    JOIN
        EMPLOYEE e
            ON ml.next_manager = e.employee_id
    WHERE
        1 = 1
        AND NOT CONTAINS(ml.path, e.employee_id)
)
-- In the final select, a cycle is found when the next manager is the same person that we started with
SELECT
    ml.start_employee AS employee_id,
    ARRAY_JOIN(ml.path || ml.next_manager, ', ') AS full_cycle_path
FROM
    manager_loop ml
WHERE
    1 = 1
    AND next_manager = start_employee;