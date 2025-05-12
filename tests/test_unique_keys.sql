USE memory.default;

-- employee_id must be unique
SELECT 'employee_pk_unique' AS test, COUNT(*) = 0 AS pass
FROM (
    SELECT employee_id, COUNT(*) AS cnt
    FROM   employee
    GROUP  BY employee_id
    HAVING COUNT(*) > 1
)

-- supplier_id must be unique
UNION ALL
SELECT 'supplier_pk_unique', COUNT(*) = 0
FROM (
    SELECT supplier_id
    FROM   supplier
    GROUP  BY supplier_id
    HAVING COUNT(*) > 1
);
