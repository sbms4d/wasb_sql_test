CREATE TABLE TEMP_EXPENSE ( -- I created the temporary table because it did not contain the employee_id in the files in the receipts_from_last_night folder
    full_name VARCHAR,
    unit_price DECIMAL(8,2),
    quantity TINYINT
);

INSERT INTO TEMP_EXPENSE VALUES
    ('Andrea Ghibaudi', 300, 1),
    ('Alex Jacobson', 6.50, 14),
    ('Alex Jacobson', 11.00, 20),
    ('Alex Jacobson', 22.00, 18)
    ('Alex Jacobson', 13.00, 75)
    ('Darren Poynton', 40.00, 9)
    ('Umberto Torrielli', 17.50, 4);

CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8,2),
    quantity TINYINT
);

INSERT INTO EXPENSE (employee_id, unit_price, quantity) --I did the join using the employee table
SELECT
    e.employee_id,
    s.unit_price,
    s.quantity
FROM STAGING_EXPENSE s
INNER JOIN EMPLOYEE e ON CONCAT(e.first_name, ' ', e.last_name) = s.full_name;