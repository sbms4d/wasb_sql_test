USE memory.default;

WITH RECURSIVE approval_cycles (employee_id, manager_id, path) AS (
    SELECT
        employee_id,
        manager_id,
        ARRAY[CAST(employee_id AS VARCHAR)] AS path
    FROM
        EMPLOYEE
    UNION ALL
    SELECT
        ac.employee_id,
        m.manager_id,
        ac.path || CAST(m.employee_id AS VARCHAR)
    FROM
        approval_cycles ac
        JOIN EMPLOYEE m ON ac.manager_id = m.employee_id
    WHERE
        NOT contains(ac.path, CAST(m.employee_id AS VARCHAR))
)
SELECT
    employee_id,
    path AS cycle
FROM
    approval_cycles
WHERE
    contains(path, CAST(manager_id AS VARCHAR));