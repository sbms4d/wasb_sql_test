USE memory.default;

/*
Test 1: Row Count Checks
These queries return the total number of rows in each table.
This is useful for tracking table growth and verifying data loads.
*/
SELECT
    'EMPLOYEE' AS table_name, 
    COUNT(*) AS row_count 
FROM
    EMPLOYEE
UNION ALL
SELECT
    'EXPENSE' AS table_name, 
    COUNT(*) AS row_count 
FROM
    EXPENSE
UNION ALL
SELECT
    'SUPPLIER' AS table_name,
    COUNT(*) AS row_count 
FROM
    SUPPLIER
UNION ALL
SELECT
    'INVOICE' AS table_name, 
    COUNT(*) AS row_count
FROM
    INVOICE;

/*
Test 2: Null Value Checks for Primary Keys
These queries check for NULL values in primary key columns.
These columns should never be null. An ideal result is 0.
*/
SELECT
    'EMPLOYEE' AS table_name, 
    COUNT(*) AS null_employee_ids 
FROM 
    EMPLOYEE
WHERE
    1 = 1
    AND employee_id IS NULL
UNION ALL
SELECT
    'SUPPLIER' AS table_name,
    COUNT(*) AS null_supplier_ids
FROM
    SUPPLIER
WHERE
    1 = 1
    AND supplier_id IS NULL;

/*
Test 3: Uniqueness Checks for Primary Keys
These queries identify duplicate primary key values.
An ideal result is an empty set.
*/
SELECT
    employee_id,
    COUNT(*)
FROM
    EMPLOYEE
GROUP BY
    employee_id
HAVING
    COUNT(*) > 1;

SELECT
    supplier_id,
    COUNT(*)
FROM
    SUPPLIER
GROUP BY
    supplier_id
HAVING
    COUNT(*) > 1;

/*
Test 4: Data Constraint Checks
This query checks for any records that violate logical data constraints,
such as negative prices or quantities.
An ideal result is an empty set.
*/
SELECT
    employee_id,
    unit_price,
    quantity
FROM
    EXPENSE
WHERE
    1 = 1
    AND unit_price <= 0 OR quantity <= 0;

-- Check for negative invoice amounts
SELECT
    supplier_id,
    invoice_amount
FROM
    INVOICE
WHERE
    1 = 1
    AND invoice_amount <= 0;