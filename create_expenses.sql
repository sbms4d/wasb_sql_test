USE MEMORY.DEFAULT;

-- Create EXPENSE table using a CTE
CREATE TABLE IF NOT EXISTS EXPENSE AS
WITH EXPENSE_WITH_FULL_NAME (employee_full_name, unit_price, quantity) AS (
    VALUES
        ('Alex Jacobson', 6.50, 14),
        ('Alex Jacobson', 11.00, 20),
        ('Alex Jacobson', 22.00, 18),
        ('Alex Jacobson', 13.00, 75),
        ('Andrea Ghibaudi', 40.00, 9),
        ('Andrea Ghibaudi', 17.50, 4)
),
EXPENSE_WITH_ID (employee_id, unit_price, quantity) AS (
    SELECT
        EMPLOYEE.employee_id,
        CAST(TMP_EXPENSE.unit_price AS DECIMAL(8, 2)) AS unit_price,
        CAST(TMP_EXPENSE.quantity AS TINYINT) AS quantity
    FROM
        EMPLOYEE
    INNER JOIN
        EXPENSE_WITH_FULL_NAME TMP_EXPENSE
    ON
        EMPLOYEE.first_name = SPLIT_PART(TMP_EXPENSE.employee_full_name, ' ', 1)
        AND EMPLOYEE.last_name = SPLIT_PART(TMP_EXPENSE.employee_full_name, ' ', 2)
)
SELECT
    CAST(employee_id AS INT) AS employee_id,
    CAST(unit_price AS DECIMAL(8, 2)) AS unit_price,
    CAST(quantity AS TINYINT) AS quantity
FROM EXPENSE_WITH_ID;