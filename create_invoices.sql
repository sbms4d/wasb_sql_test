-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- Drop tables if they already exist
DROP TABLE IF EXISTS INVOICE;
DROP TABLE IF EXISTS SUPPLIER;

-- Create the SUPPLIER table with appropriate data types
CREATE TABLE SUPPLIER (
    supplier_id TINYINT,
    name VARCHAR
);

-- Insert suppliers sorted alphabetically by name
INSERT INTO SUPPLIER (supplier_id, name) VALUES
    (1, 'Catering Plus'),
    (2, 'Dave''s Discos'),
    (3, 'Entertainment tonight'),
    (4, 'Ice Ice Baby'),
    (5, 'Party Animals');

-- Create the INVOICE table with appropriate data types as specified in requirements
CREATE TABLE INVOICE (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- Manually insert invoice data from finance/invoices_due/*.txt files
INSERT INTO INVOICE (supplier_id, invoice_amount, due_date) VALUES
    (1, 2000.00, DATE '2025-02-28'),
    (1, 1500.00, DATE '2025-03-31'),
    (2, 500.00, DATE '2025-01-31'),
    (3, 6000.00, DATE '2025-03-31'),
    (4, 4000.00, DATE '2025-06-30'),
    (5, 6000.00, DATE '2025-03-31');

-- Verify the tables were created successfully
SHOW TABLES FROM memory.default;

-- Check table structures
DESCRIBE memory.default.SUPPLIER;
DESCRIBE memory.default.INVOICE;

-- Verify all supplier data was inserted correctly
SELECT * FROM SUPPLIER ORDER BY supplier_id;

-- Verify all invoice data was inserted correctly
SELECT * FROM INVOICE ORDER BY supplier_id, due_date;

-- Check for any invalid supplier references (invoices for suppliers that don't exist)
SELECT i.supplier_id, i.invoice_amount, i.due_date
FROM INVOICE i
LEFT JOIN SUPPLIER s ON i.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;

-- Display invoices with supplier details for verification
SELECT 
    i.supplier_id,
    s.name AS supplier_name,
    i.invoice_amount,
    i.due_date
FROM INVOICE i
LEFT JOIN SUPPLIER s ON i.supplier_id = s.supplier_id
ORDER BY i.supplier_id, i.due_date;

-- Calculate total invoices per supplier
SELECT 
    i.supplier_id,
    s.name AS supplier_name,
    COUNT(*) AS number_of_invoices,
    SUM(i.invoice_amount) AS total_invoice_amount
FROM INVOICE i
LEFT JOIN SUPPLIER s ON i.supplier_id = s.supplier_id
GROUP BY i.supplier_id, s.name
ORDER BY i.supplier_id;

-- Verify all due dates are last day of the month
SELECT 
    supplier_id,
    invoice_amount,
    due_date,
    CASE 
        WHEN due_date = LAST_DAY_OF_MONTH(due_date) THEN 'Valid'
        ELSE 'Invalid - not last day of month'
    END AS date_validation
FROM INVOICE;
