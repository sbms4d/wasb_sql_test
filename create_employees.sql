USE memory.default;

-- Drop table if exists to allow re-running the script
DROP TABLE IF EXISTS employee;

-- Create the EMPLOYEE table based on hr/employee_index.csv
-- employee_id and manager_id are TINYINT as per requirements
CREATE TABLE employee
(
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

-- Insert all employees from hr/employee_index.csv
INSERT INTO employee
VALUES
    (1, 'Ian', 'James', 'CEO', 4),
    (2, 'Umberto', 'Torrielli', 'CSO', 1),
    (3, 'Alex', 'Jacobson', 'MD EMEA', 2),
    (4, 'Darren', 'Poynton', 'CFO', 2),
    (5, 'Tim', 'Beard', 'MD APAC', 2),
    (6, 'Gemma', 'Dodd', 'COS', 1),
    (7, 'Lisa', 'Platten', 'CHR', 6),
    (8, 'Stefano', 'Camisaca', 'GM Activation', 2),
    (9, 'Andrea', 'Ghibaudi', 'MD NAM', 2)
;