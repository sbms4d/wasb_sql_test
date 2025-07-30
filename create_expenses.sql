USE memory.default;

CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);
    
INSERT INTO EXPENSE
    VALUES
    (3, 6.5, 14),
    (3, 20, 11),
    (3, 22, 18),
    (3, 13, 75),
    (9, 300, 1),
    (4, 40, 9),
    (2, 17.5, 4);