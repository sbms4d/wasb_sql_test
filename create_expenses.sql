-- This file creates the EXPENSE table and loads all our receipts
USE memory.default;

CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Loading data from finance/receipts_from_last_night/*.txt
INSERT INTO EXPENSE VALUES
    (3, 13.0, 75),
    (3, 22.0, 18),
    (4, 40.0, 9),
    (9, 300.0, 1),
    (2, 17.5, 4),
    (3, 11.0, 20),
    (3, 6.5, 14);
