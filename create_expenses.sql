USE memory.default;

/*
Same as for create_employees.sql...
*/
CREATE TABLE IF NOT EXISTS EXPENSE (
    employee_id     TINYINT,
    unit_price      DECIMAL(8, 2),
    quantity        TINYINT
);

-- Data as shown in finance/receipts_from_last_night/*.txt. Again, due to data sample size, I've simply manually looked up all of the employees ids and their respective names
INSERT INTO EXPENSE VALUES
    (3, 6.50, 14),
    (3, 11.00, 20),
    (3, 22.00, 18),
    (3, 13.00, 75),
    (9, 300.00, 1),
    (4, 40.00, 9),
    (2, 17.50, 4);