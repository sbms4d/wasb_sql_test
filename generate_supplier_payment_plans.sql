CREATE TABLE memory.default.supplier_payment_plan (
    supplier_id TINYINT,
    supplier_name VARCHAR,
    payment_amount DECIMAL(8, 2),
    balance_outstanding DECIMAL(8, 2),
    payment_date DATE
);

INSERT INTO memory.default.supplier_payment_plan (supplier_id, supplier_name, payment_amount, balance_outstanding, payment_date) VALUES
(1, 'Catering Plus', 1750.00, 3500.00, DATE '2025-07-31'),
(1, 'Catering Plus', 1750.00, 1750.00, DATE '2025-08-31'),

(2, 'Dave''s Discos', 250.00, 500.00, DATE '2025-05-31'),
(2, 'Dave''s Discos', 250.00, 250.00, DATE '2025-06-30'),

(3, 'Entertainment tonight', 3000.00, 6000.00, DATE '2025-07-31'),
(3, 'Entertainment tonight', 3000.00, 3000.00, DATE '2025-08-31'),

(4, 'Ice Ice Baby', 1333.34, 4000.00, DATE '2025-09-30'),
(4, 'Ice Ice Baby', 1333.33, 2666.66, DATE '2025-10-31'),
(4, 'Ice Ice Baby', 1333.33, 1333.33, DATE '2025-11-30'),

(5, 'Party Animals', 3000.00, 6000.00, DATE '2025-07-31'),
(5, 'Party Animals', 3000.00, 3000.00, DATE '202
