USE memory.default;

CREATE TABLE supplier (
    supplier_id TINYINT,
    name VARCHAR
);

CREATE TABLE invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

INSERT INTO supplier (supplier_id, name) VALUES
(1, 'Catering Plus'),
(2, 'Dave''s Discos'),
(3, 'Entertainment tonight'),
(4, 'Ice Ice Baby'),
(5, 'Party Animals');

INSERT INTO invoice (supplier_id, invoice_ammount, due_date) VALUES
(5, 6000.00, DATE '2026-01-31'),
(1, 2000.00, DATE '2025-12-31'),
(1, 1500.00, DATE '2026-01-31'),
(2, 500.00, DATE '2025-11-30'),
(3, 6000.00, DATE '2026-01-31'),
(4, 4000.00, DATE '2026-04-30');
