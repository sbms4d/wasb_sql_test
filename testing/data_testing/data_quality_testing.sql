-- ===============================
-- DATA QUALITY TESTS
-- ===============================

USE memory.default;

-- Referential integrity testing:
-- Expenses with non-existing employee_ids
SELECT COUNT(*) 
FROM EXPENSE a 
LEFT JOIN EMPLOYEE b ON a.employee_id = b.employee_id 
WHERE b.employee_id IS NULL;

-- Invoices with non-existing supplier_ids
SELECT COUNT(*) 
FROM INVOICE a 
LEFT JOIN SUPPLIER b ON a.supplier_id = b.supplier_id 
WHERE b.supplier_id IS NULL;