-- Create brz_expenses table
USE memory.default;
DROP TABLE IF EXISTS brz_expenses;
CREATE TABLE brz_expenses (
    employee_full_name VARCHAR,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Insert data from receipts_from_last_night/*.txt files
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Alex Jacobson', 6.5, 14);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Alex Jacobson', 11.0, 20);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Alex Jacobson', 22.0, 18);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Alex Jacobson', 13.0, 75);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Andrea Ghibaudi', 0.0, 1);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Darren Poynton', 40.0, 9);
INSERT INTO brz_expenses (employee_full_name, unit_price, quantity) VALUES ('Umberto Torrielli', 17.5, 4);