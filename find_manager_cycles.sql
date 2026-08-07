USE memory.default;

WITH RECURSIVE manager_chain (
start_employee_id,
next_employee_id,
path,
cycle_start
) AS (
SELECT
employee_id AS start_employee_id,
manager_id AS next_employee_id,
ARRAY[employee_id] AS path,
CAST(NULL AS TINYINT) AS cycle_start
FROM EMPLOYEE

UNION ALL

SELECT
mc.start_employee_id,
e.manager_id AS next_employee_id,
CONCAT(mc.path, ARRAY[e.employee_id]) AS path,
IF(
CONTAINS(mc.path, e.employee_id),
e.employee_id,
CAST(NULL AS TINYINT)
) AS cycle_start
FROM manager_chain mc
JOIN EMPLOYEE e
ON mc.next_employee_id = e.employee_id
WHERE mc.cycle_start IS NULL
)

SELECT
start_employee_id AS employee_id,
ARRAY_JOIN(
TRANSFORM(
SLICE(
path,
ARRAY_POSITION(path, cycle_start),
CARDINALITY(path) - ARRAY_POSITION(path, cycle_start)
),
x -> CAST(x AS VARCHAR)
),
','
) AS loop
FROM manager_chain
WHERE cycle_start = start_employee_id
ORDER BY employee_id;