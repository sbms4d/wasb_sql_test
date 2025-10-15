USE memory.default;

-- Drop and recreate supplier table
DROP TABLE IF EXISTS supplier;
CREATE TABLE supplier (
    supplier_id TINYINT,
    name VARCHAR
);

-- Drop and recreate invoice table
DROP TABLE IF EXISTS invoice;
CREATE TABLE invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

-- Insert sample suppliers
INSERT INTO supplier (supplier_id, name) VALUES
(1, 'Catering Plus'),
(2, 'Party Animals');

-- Insert sample invoices
-- Catering Plus has 2 invoices: 2000 due in 2 months, 1500 due in 3 months
-- Party Animals has 1 invoice: 3000 due in 1 month
INSERT INTO invoice (supplier_id, invoice_ammount, due_date) VALUES
(1, 2000.00, DATE '2025-12-31'),
(1, 1500.00, DATE '2026-01-31'),
(2, 3000.00, DATE '2025-11-30');

--Expected Output:
--supplier_id	supplier_name	payment_amount	balance_outstanding	payment_date
--1	Catering Plus	1000.00	3500.00	2025-10-31
--1	Catering Plus	1000.00	3500.00	2025-11-30
--1	Catering Plus	1000.00	3500.00	2025-12-31
--1	Catering Plus	500.00	3500.00	2026-01-31
--2	Party Animals	3000.00	3000.00	2025-10-31