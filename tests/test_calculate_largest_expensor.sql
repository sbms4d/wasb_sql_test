USE memory.default;

-- Drop and recreate employee table
DROP TABLE IF EXISTS employee;
CREATE TABLE employee (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

-- Drop and recreate expense table
DROP TABLE IF EXISTS expense;
CREATE TABLE expense (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Insert employees and managers
INSERT INTO employee (employee_id, first_name, last_name, job_title, manager_id) VALUES
(1, 'Alex', 'Jacobson', 'Developer', 3),
(2, 'Gemma', 'Dodd', 'Developer', 3),
(3, 'Umberto', 'Torrielli', 'Manager', NULL);

-- Insert expenses
-- Alex: 20 * 60 = 1200  should be included
-- Gemma: 10 * 50 = 500  should not be included
-- Umberto: 100 * 10 = 1000  exactly 1000, should be excluded (strict > 1000)
INSERT INTO expense (employee_id, unit_price, quantity) VALUES
(1, 60.00, 20),
(2, 50.00, 10),
(3, 10.00, 100);

-- expected output
-- employee_id | employee_name | manager_id |   manager_name    | total_expensed_amount
---------------+---------------+------------+-------------------+-----------------------
--           1 | Alex Jacobson |          3 | Umberto Torrielli |               1200.00
