-- Drop the EXPENSE table if it already exists to ensure a clean creation.
DROP TABLE IF EXISTS memory.default.EXPENSE;

-- Create the EXPENSE table in the 'memory.default' schema.
CREATE TABLE memory.default.EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Insert data into the EXPENSE table.
-- The employee_id is retrieved by joining with the EMPLOYEE table
-- on the lowercase concatenation of first_name and last_name.
INSERT INTO memory.default.EXPENSE (employee_id, unit_price, quantity)
SELECT
    e.employee_id,
    csv_data."Unit Price", -- Double quotes for column name with space
    csv_data.Quantity
FROM
    (VALUES
        -- Each ROW corresponds to a line in your provided CSV data.
        -- Format: (Employee_Name, Item_Description, Unit_Price, Quantity)
        ROW('Alex Jacobson', 'Drinks, lots of drinks', 6.50, 14),
        ROW('Alex Jacobson', 'More Drinks', 11.00, 20),
        ROW('Alex Jacobson', 'So Many Drinks!', 22.00, 18),
        ROW('Alex Jacobson', 'I bought everyone in the bar a drink!', 13.00, 75),
        ROW('Andrea Ghibaudi', 'Flights from Mexico back to New York', 300.00, 1),
        ROW('Darren Poynton', 'Ubers to get us all home', 40.00, 9),
        ROW('Umberto Torrielli', 'I had too much fun and needed something to eat', 17.50, 4)
    ) AS csv_data ("Employee", "Items", "Unit Price", Quantity) -- Define column aliases for the VALUES table
JOIN
    memory.default.EMPLOYEE e
ON
    -- Join condition: lowercase full name from CSV matches lowercase first_name + ' ' + last_name from EMPLOYEE table
    LOWER(csv_data."Employee") = LOWER(e.first_name || ' ' || e.last_name);

-- Optional: Test queries to verify table creation and data insertion.
-- Uncomment these lines and run them separately in your Trino client
-- to see the table content and structure.

-- SELECT * FROM memory.default.EXPENSE;
-- SHOW COLUMNS FROM memory.default.EXPENSE;
