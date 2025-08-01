USE memory.default;
-- Let's check paths employee -> their manager -> their manager -> ...
-- We stop when we encounter employee_id already present in the path
-- If the last employee_id is the same as the one we started with, it means we have a cycle

WITH RECURSIVE cycle(employee_id, path) AS (
    SELECT employee_id, ARRAY[manager_id]
    FROM employee

    UNION ALL

    SELECT c.employee_id, path || ARRAY[e.manager_id]
    FROM cycle c
    JOIN employee e ON c.path[cardinality(c.path)] = e.employee_id
    WHERE NOT contains(c.path, e.manager_id)
)
SELECT *
FROM cycle
WHERE contains(path, employee_id);