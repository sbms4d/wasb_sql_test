-- Ensure primary‑key columns are never NULL
USE memory.default;

SELECT 'employee_pk_not_null' AS test, COUNT(*) = 0 AS pass
FROM employee
WHERE employee_id IS NULL

UNION ALL

SELECT 'supplier_pk_not_null', COUNT(*) = 0
FROM supplier
WHERE supplier_id IS NULL;
