-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- Drop table if it already exists
DROP TABLE IF EXISTS EXPENSE;

-- Create the EXPENSE table with appropriate data types
CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Manually insert expense data from finance/receipts_from_last_night/*.txt files
INSERT INTO EXPENSE (employee_id, unit_price, quantity) VALUES
    (3, 6.50, 14),
    (3, 11.00, 20),
    (3, 22.00, 18),
    (3, 13.00, 75),
    (9, 300.00, 1),
    (4, 40.00, 9),
    (2, 17.50, 4);

-- Verify the table was created successfully
SHOW TABLES FROM memory.default;

-- Check table structure
DESCRIBE memory.default.EXPENSE;

-- Verify all data was inserted correctly
SELECT * FROM EXPENSE ORDER BY employee_id, unit_price;

-- Check for any invalid employee references (expenses for employees that don't exist)
SELECT e.employee_id, e.unit_price, e.quantity
FROM EXPENSE e
LEFT JOIN EMPLOYEE emp ON e.employee_id = emp.employee_id
WHERE emp.employee_id IS NULL;

-- Display expenses with employee details for verification
SELECT 
    e.employee_id,
    CONCAT(emp.first_name, ' ', emp.last_name) AS employee_name,
    emp.job_title,
    e.unit_price,
    e.quantity,
    (e.unit_price * e.quantity) AS total_amount
FROM EXPENSE e
LEFT JOIN EMPLOYEE emp ON e.employee_id = emp.employee_id
ORDER BY e.employee_id, e.unit_price;

-- Calculate total expenses per employee
SELECT 
    e.employee_id,
    CONCAT(emp.first_name, ' ', emp.last_name) AS employee_name,
    COUNT(*) AS number_of_receipts,
    SUM(e.unit_price * e.quantity) AS total_expensed_amount
FROM EXPENSE e
LEFT JOIN EMPLOYEE emp ON e.employee_id = emp.employee_id
GROUP BY e.employee_id, emp.first_name, emp.last_name
ORDER BY total_expensed_amount DESC;
