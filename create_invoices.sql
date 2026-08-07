USE memory.default;

CREATE TABLE SUPPLIER (
supplier_id TINYINT,
name VARCHAR
);

CREATE TABLE INVOICE (
supplier_id TINYINT,
invoice_ammount DECIMAL(8,2),
due_date DATE
);

INSERT INTO SUPPLIER VALUES
(1, 'Catering Plus'),
(2, 'Dave''s Discos'),
(3, 'Entertainment tonight'),
(4, 'Ice Ice Baby'),
(5, 'Party Animals');

INSERT INTO INVOICE VALUES
(1, 2000.00, DATE '2026-10-31'),
(1, 1500.00, DATE '2026-11-30'),
(2, 500.00, DATE '2026-09-30'),
(3, 6000.00, DATE '2026-11-30'),
(4, 4000.00, DATE '2027-02-28'),
(5, 6000.00, DATE '2026-11-30');