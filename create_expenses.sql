CREATE TABLE memory.default.expense (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

INSERT INTO memory.default.expense (employee_id, unit_price, quantity) VALUES
(2, 25.50, 10),
(3, 12.75, 8),
(5, 100.00, 5),
(6, 75.00, 4),
(9, 150.00, 3),
(12, 120.00, 7),
(13, 80.00, 10),
(4, 60.00, 9),
(7, 95.00, 2),
(10, 110.00, 6);
