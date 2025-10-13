USE memory.default;

-- Test 1: Check for expenses logged by non-existent employees.
-- This query identifies any employee_id in the EXPENSE table
-- that does not have a corresponding entry in the EMPLOYEE table.
-- An ideal result is an empty set, indicating no orphaned expense records.
SELECT
e.employee_id
FROM
    EXPENSE e
LEFT JOIN
    EMPLOYEE emp
        ON e.employee_id = emp.employee_id
WHERE
    1 = 1
    AND emp.employee_id IS NULL;

-- Test 2: Check for employees with non-existent managers.
-- This query checks for any manager_id in the EMPLOYEE table that does not
-- correspond to a valid employee_id in the same table. This is a self-referencing
-- foreign key check. The CEO's manager_id might be NULL, so we exclude that.
-- An ideal result is an empty set.
SELECT
    emp.employee_id,
    emp.manager_id
FROM
    EMPLOYEE emp
LEFT JOIN
    EMPLOYEE mgr
        ON emp.manager_id = mgr.employee_id
WHERE
    1 = 1
    AND mgr.employee_id IS NULL
    AND emp.manager_id IS NOT NULL;

-- Test 3: Check for invoices from non-existent suppliers.
-- This query looks for any supplier_id in the INVOICE table that
-- does not exist in the SUPPLIER table.
-- A clean result (empty set) means all invoices are linked to valid suppliers.
SELECT
    i.supplier_id
FROM
    INVOICE i
LEFT JOIN
    SUPPLIER s 
        ON i.supplier_id = s.supplier_id
WHERE
    1 = 1
    AND s.supplier_id IS NULL;