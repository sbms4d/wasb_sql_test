-- Create EMPLOYEE table for SExI system
CREATE TABLE IF NOT EXISTS memory.default.EMPLOYEE (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    manager_id TINYINT
);

-- Insert all employee data from hr/employee_index.csv
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (1, 'Ian', 'James', 4);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (2, 'Umberto', 'Torrielli', 1);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (3, 'Alex', 'Jacobson', 2);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (4, 'Darren', 'Poynton', 2);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (5, 'Tim', 'Beard', 2);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (6, 'Gemma', 'Dodd', 1);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (7, 'Lisa', 'Platten', 6);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (8, 'Stefano', 'Camisaca', 2);
INSERT INTO memory.default.EMPLOYEE (employee_id, first_name, last_name, manager_id) VALUES (9, 'Andrea', 'Ghibaudi', 2);
