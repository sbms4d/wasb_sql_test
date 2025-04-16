-- This file creates the SUPPLIER and INVOICE tables and loads our invoice data
USE memory.default;

-- First create the SUPPLIER table
CREATE TABLE SUPPLIER (
    supplier_id TINYINT,
    name VARCHAR
);

-- Load supplier data from finance/invoices_due/*.txt
INSERT INTO SUPPLIER VALUES
    (1, 'Catering Plus'),
    (2, 'Dave''s Discos'),
    (3, 'Entertainment tonight'),
    (4, 'Ice Ice Baby'),
    (5, 'Party Animals');

-- Now create the INVOICE table
CREATE TABLE INVOICE (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- Load invoice data from finance/invoices_due/*.txt
INSERT INTO INVOICE VALUES
    (1, 1500.0, DATE '2025-07-31'),
    (2, 500.0, DATE '2025-07-31'),
    (4, 4000.0, DATE '2025-07-31'),
    (1, 2000.0, DATE '2025-07-31'),
    (3, 6000.0, DATE '2025-07-31'),
    (5, 6000.0, DATE '2025-07-31');
