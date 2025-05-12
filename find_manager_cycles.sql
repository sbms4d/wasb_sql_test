/*-----------------------------------------------------------
  find_manager_cycles.sql
  Detects cycles in EMPLOYEE.manager_id chains
-----------------------------------------------------------*/

USE memory.default;

WITH RECURSIVE chain(employee_id, manager_id, path) AS (
    -- start at every employee
    SELECT employee_id,
           manager_id,
           ARRAY[employee_id]                 -- visited nodes
    FROM   employee

    UNION ALL

    -- walk up one manager at a time
    SELECT e.employee_id,
           e.manager_id,
           concat(c.path, ARRAY[e.employee_id])
    FROM   chain    c
    JOIN   employee e ON e.employee_id = c.manager_id
    -- stop expanding a branch once the next manager
    -- is already in the path  (prevents infinite loop)
    WHERE  e.manager_id IS NOT NULL
      AND  NOT contains(c.path, e.employee_id)
)

/* Any row where manager_id already appears in path means
   the current node closes a loop. */
SELECT DISTINCT
       employee_id,
       array_join(
           concat(
               slice(                              -- keep only the loop section
                   path,
                   array_position(path, manager_id),
                   cardinality(path) - array_position(path, manager_id) + 1
               ),
               ARRAY[manager_id]                  -- close the ring
           ),
           ' -> '
       ) AS cycle_path
FROM   chain
WHERE  manager_id IS NOT NULL
  AND  contains(path, manager_id)   -- cycle detected
ORDER  BY employee_id;
