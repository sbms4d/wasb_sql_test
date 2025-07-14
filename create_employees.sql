-- When interacting with trino, `USE` the `memory.default` catalogue.schema.
USE memory.default;

-- Drop table if it already exists
DROP TABLE IF EXISTS EMPLOYEE;

-- Create the EMPLOYEE table with appropriate data types
CREATE TABLE EMPLOYEE (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

-- Manually insert the employee data as Trino doesn't support direct CSV import
INSERT INTO EMPLOYEE (employee_id, first_name, last_name, job_title, manager_id) VALUES
    (1, 'Ian', 'James', 'CEO', 4),
    (2, 'Umberto', 'Torrielli', 'CSO', 1),
    (3, 'Alex', 'Jacobson', 'MD EMEA', 2),
    (4, 'Darren', 'Poynton', 'CFO', 2),
    (5, 'Tim', 'Beard', 'MD APAC', 2),
    (6, 'Gemma', 'Dodd', 'COS', 1),
    (7, 'Lisa', 'Platten', 'CHR', 6),
    (8, 'Stefano', 'Camisaca', 'GM Activation', 2),
    (9, 'Andrea', 'Ghibaudi', 'MD NAM', 2);

-- Verify the table was created successfully
SHOW TABLES FROM memory.default;

-- Check table structure
DESCRIBE memory.default.EMPLOYEE;

-- Verify all data was inserted correctly
SELECT * FROM EMPLOYEE ORDER BY employee_id;

-- Check for any invalid manager references (managers that don't exist as employees)
SELECT e.employee_id, e.first_name, e.last_name, e.manager_id
FROM EMPLOYEE e
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
WHERE e.manager_id IS NOT NULL AND m.employee_id IS NULL;

-- Display employee hierarchy for verification
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    e.manager_id,
    CONCAT(m.first_name, ' ', m.last_name) AS manager_name
FROM EMPLOYEE e
LEFT JOIN EMPLOYEE m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;
