USE memory.default;

-- NOTE: employee table must be created first (see create_employees.sql)

-- Drop table if exists to allow re-running the script
DROP TABLE IF EXISTS expense;

-- Create the EXPENSE table
CREATE TABLE expense (
  employee_id TINYINT,
  unit_price  DECIMAL(8, 2),
  quantity    TINYINT
);

-- Insert expenses from finance/receipts_from_last_night
-- Mapping employee names to IDs via INNER JOIN on employee table
-- Expenses without a matching employee are excluded
INSERT INTO expense
SELECT 
  e.employee_id,
  r.unit_price,
  r.quantity
FROM (
  VALUES
    ('Alex Jacobson',     DECIMAL '6.50',   TINYINT '14'),
    ('Alex Jacobson',     DECIMAL '11.00',  TINYINT '20'),
    ('Alex Jacobson',     DECIMAL '22.00',  TINYINT '18'),
    ('Alex Jacobson',     DECIMAL '13.00',  TINYINT '75'),
    ('Andrea Ghibaudi',   DECIMAL '300.00', TINYINT '1'),
    ('Darren Poynton',    DECIMAL '40.00',  TINYINT '9'),
    ('Umberto Torrielli', DECIMAL '17.50',  TINYINT '4')
) AS r(employee_name, unit_price, quantity)
INNER JOIN employee e 
  ON e.first_name || ' ' || e.last_name = r.employee_name;