-- create_employees.sql

-- Drop the EMPLOYEE table if it already exists to ensure a clean creation.
-- This is useful for re-running the script.
DROP TABLE IF EXISTS memory.default.EMPLOYEE;

-- Create the EMPLOYEE table in the 'memory.default' schema.
-- employee_id and manager_id are set to TINYINT as requested.
-- Other columns are set to VARCHAR to accommodate text data from the CSV.
CREATE TABLE memory.default.EMPLOYEE (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

-- Insert data into the EMPLOYEE table.
-- For manager_id, use NULL for employees who do not have a manager.
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, job_title, manager_id) VALUES
(1,'Ian','James','CEO','4),
(2,'Umberto','Torrielli','CSO','1),
(3,'Alex','Jacobson','MD EMEA','2),
(4,'Darren','Poynton','CFO','2),
(5,'Tim','Beard','MD APAC','2),
(6,'Gemma','Dodd','COS','1),
(7,'Lisa','Platten','CHR','6),
(8,'Stefano','Camisaca','GM Activation','2),
(9,'Andrea','Ghibaudi','MD NAM','2);

-- Optional: Verify the table creation and data insertion
-- SELECT * FROM memory.default.EMPLOYEE;
-- SHOW COLUMNS FROM memory.default.EMPLOYEE;
