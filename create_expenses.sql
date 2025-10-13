CREATE TABLE memory.default.sexi_expense (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

INSERT INTO memory.default.sexi_expense (employee_id, unit_price, quantity)
SELECT e.employee_id, v.unit_price, v.quantity
FROM (
  VALUES
    ('Alex','Jacobson',  6.50, 14),
    ('Alex','Jacobson', 11.00, 20),
    ('Alex','Jacobson', 22.00, 18),
    ('Alex','Jacobson', 13.00, 75),
    ('Andrea','Ghibaudi',300.00, 1),
    ('Darren','Poynton', 40.00,  9),
    ('Umberto','Torrielli',17.50, 4)
) AS v(first_name, last_name, unit_price, quantity)
JOIN memory.default.employee e
  ON e.first_name = v.first_name
 AND e.last_name  = v.last_name;
