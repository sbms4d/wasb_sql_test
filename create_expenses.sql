-- EXPENSE table  (data from finance/receipts_from_last_night/*.txt)
USE memory.default;

DROP TABLE IF EXISTS expense;

CREATE TABLE expense (
    employee_id TINYINT,
    unit_price  DECIMAL(8,2),
    quantity    TINYINT
);

INSERT INTO expense (employee_id, unit_price, quantity) 
VALUES
-- Alex Jacobson  (employee_id = 3)
(3,  6.50, 14),
(3, 11.00, 20),
(3, 22.00, 18),
(3, 13.00, 75),
-- Andrea Ghibaudi (employee_id = 9)
(9,300.00,  1),
-- Darren Poynton (employee_id = 4)
(4, 40.00,  9),
-- Umberto Torrielli (employee_id = 2)
(2, 17.50,  4);
