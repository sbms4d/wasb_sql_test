USE memory.default;

CREATE OR REPLACE VIEW manager_cycles AS ( SELECT * FROM (
    -- Create recursive MANAGERS_CTE with all the managers with their employee ID list.
    WITH RECURSIVE MANAGERS_CTE (
        manager_id
        , employee_id
        , employee_id_list
        , level
    ) AS (
        -- Anchor: All managers
        SELECT 
            manager_id
            , employee_id
            , cast(employee_id as VARCHAR) AS employee_id_list
            , 0 as level
        FROM EMPLOYEE

        UNION ALL

        -- Recursive: Add recursively the employees of each manager's employee
        SELECT
            man.manager_id
            , emp.employee_id
            , concat(man.employee_id_list, '; ', cast(emp.employee_id as VARCHAR)) AS employee_id_list
            , level + 1
        FROM EMPLOYEE AS emp
        -- Recursive over each employee if it is also a manager
        INNER JOIN MANAGERS_CTE AS man
            ON man.employee_id = emp.manager_id
        -- Avoid infinite recursion
        WHERE position(cast(emp.employee_id as VARCHAR) in man.employee_id_list) = 0
    )

    -- List of employees that form a managing loop.
    SELECT
        manager_id
        , max(employee_id_list) AS employee_id_list
        , max(level) AS subordinates_level
    FROM MANAGERS_CTE
    -- Filter for managers that are in their own recursive list of employees (indicating a loop).
    WHERE position(cast(manager_id as VARCHAR) in employee_id_list) <> 0
    GROUP BY manager_id
));

SELECT * FROM manager_cycles;