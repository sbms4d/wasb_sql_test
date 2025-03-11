USE MEMORY.DEFAULT;

-- Recursive CTE to find employee-manager hierarchy loops
WITH RECURSIVE EmployeeHierarchy (employee_id, manager_id, path) AS (
    -- Base case: Start with employees who have a manager
    SELECT
        employee_id,
        manager_id,
        ARRAY[CAST(employee_id AS VARCHAR)] AS path
    FROM
        EMPLOYEE
    WHERE
        manager_id IS NOT NULL

    UNION ALL

    -- Recursive case
    SELECT
        eh.employee_id,
        e.manager_id,
        eh.path || CAST(e.employee_id AS VARCHAR)
    FROM
        EmployeeHierarchy eh
    INNER JOIN
        EMPLOYEE e
    ON
        eh.manager_id = e.employee_id
    WHERE
        NOT CONTAINS(eh.path, CAST(e.employee_id AS VARCHAR))
)

-- Final output
SELECT
    employee_id,
    ARRAY_JOIN(path, ',') AS loop
FROM
    EmployeeHierarchy
WHERE
    manager_id = employee_id;