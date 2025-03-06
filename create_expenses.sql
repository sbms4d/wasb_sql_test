USE memory.default;

DROP TABLE IF EXISTS EXPENSE;

CREATE TABLE IF NOT EXISTS EXPENSE (
    employee_id TINYINT,
    -- Employee identifier (mapped from full name)
    unit_price DECIMAL(8, 2),
    -- Price per unit
    quantity TINYINT -- Quantity purchased
);

-- Insert expense data from receipts (finance/receipts_from_last_night)
INSERT INTO
    EXPENSE (employee_id, unit_price, quantity) WITH expenses AS (
        SELECT
            *
        FROM
            (
                VALUES
                    ('Alex Jacobson', 6.50, 14),
                    ('Alex Jacobson', 11.00, 20),
                    ('Alex Jacobson', 22.00, 18),
                    ('Alex Jacobson', 13.00, 75),
                    ('Andrea Ghibaudi', 300.00, 1),
                    ('Darren Poynton', 40.00, 9),
                    ('Umberto Torrielli', 17.50, 4)
            ) AS t (full_name, unit_price, quantity)
    ),
    employees AS (
        SELECT
            employee_id,
            CONCAT (first_name, ' ', last_name) AS full_name
        FROM
            EMPLOYEE
    ),
    expenses_with_ids AS (
        SELECT
            e.employee_id,
            ex.unit_price,
            ex.quantity
        FROM
            expenses ex
            JOIN employees e ON ex.full_name = e.full_name
    )
SELECT
    employee_id,
    unit_price,
    quantity
FROM
    expenses_with_ids;