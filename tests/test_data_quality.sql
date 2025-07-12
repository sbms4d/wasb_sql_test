-- Check if all EMPLOYEES have unique ID
SELECT employee_id, COUNT(*) 
FROM EMPLOYEE 
GROUP BY employee_id 
HAVING COUNT(*) > 1;

-- Check if all EMPLOYEES have a valid manager (or NULL if they are top managers)
SELECT e.employee_id 
FROM EMPLOYEE e
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
WHERE e.manager_id IS NOT NULL AND m.employee_id IS NULL;

-- Check for EXPENSES with null or invalid values
SELECT *
FROM EXPENSE
WHERE unit_price IS NULL OR quantity IS NULL OR unit_price < 0 OR quantity < 0;

-- Check that all EXPENSES are linked to a valid EMPLOYEE
SELECT e.*
FROM EXPENSE e
LEFT JOIN EMPLOYEE m ON e.employee_id = m.employee_id
WHERE m.employee_id IS NULL

-- Check if INVOICES have future dates and positive values
SELECT *
FROM INVOICE
WHERE invoice_amount <= 0 OR due_date < CURRENT_DATE;