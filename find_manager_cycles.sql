USE memory.default;


CREATE TABLE emp_paths AS
WITH RECURSIVE paths (root_id, employee_id, manager_id, visited, depth) AS (

-- Start: one path per employee

    SELECT
        e.employee_id AS root_id,
        e.employee_id,
        e.manager_id,
        ARRAY[e.employee_id] AS visited,
        1 AS depth
    FROM employee e

    UNION ALL
    
-- Step: move to manager, stop before revisiting a node
    
    SELECT
        p.root_id,
        m.employee_id,
        m.manager_id,
        p.visited || m.employee_id,
        p.depth + 1
    FROM paths p
    JOIN employee m
      ON m.employee_id = p.manager_id
    WHERE p.depth < 10
      AND NOT contains(p.visited, m.employee_id)
)
SELECT *
FROM paths;


-- Identify paths where the next manager would close a loop

CREATE TABLE cycle_hits AS
SELECT
    p.root_id,
    p.manager_id AS loop_member,
    p.visited
FROM emp_paths p
WHERE p.manager_id IS NOT NULL
  AND contains(p.visited, p.manager_id);
 

-- Extract the actual cycle as a closed array
 
CREATE TABLE cycles AS
SELECT
    loop_member AS cycle_anchor,
    slice(
        visited,
        array_position(visited, loop_member),
        cardinality(visited) - array_position(visited, loop_member) + 1
    ) || loop_member AS loopcycle
FROM cycle_hits;


-- Final result: one row per detected cycle

SELECT DISTINCT cycle_anchor, loopcycle
FROM cycles
ORDER BY cycle_anchor, loopcycle;
