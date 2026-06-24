USE memory.default;

CREATE TABLE IF NOT EXISTS supplier (
    supplier_id TINYINT,
    name VARCHAR
);

CREATE TABLE IF NOT EXISTS invoice (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- Alphabetical list of unique suppliers
INSERT INTO supplier VALUES (1, 'Catering Plus');
INSERT INTO supplier VALUES (2, 'Dave''s Discos');
INSERT INTO supplier VALUES (3, 'Entertainment tonight');
INSERT INTO supplier VALUES (4, 'Ice Ice Baby');
INSERT INTO supplier VALUES (5, 'Party Animals');

-- Distinct individual invoices mapped by supplier_id and date offsets
INSERT INTO invoice VALUES (5, CAST(6000.00 AS DECIMAL(8,2)), DATE '2026-09-30'); -- Party Animals (3m)
INSERT INTO invoice VALUES (1, CAST(2000.00 AS DECIMAL(8,2)), DATE '2026-08-31'); -- Catering Plus / Bottles (2m)
INSERT INTO invoice VALUES (1, CAST(1500.00 AS DECIMAL(8,2)), DATE '2026-09-30'); -- Catering Plus / Food (3m)
INSERT INTO invoice VALUES (2, CAST(500.00 AS DECIMAL(8,2)), DATE '2026-07-31');  -- Dave's Discos (1m)
INSERT INTO invoice VALUES (3, CAST(6000.00 AS DECIMAL(8,2)), DATE '2026-09-30'); -- Entertainment tonight (3m)
INSERT INTO invoice VALUES (4, CAST(4000.00 AS DECIMAL(8,2)), DATE '2026-12-31'); -- Ice Ice Baby (6m)