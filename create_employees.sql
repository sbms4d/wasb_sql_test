CREATE TABLE memory.default.employee (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    role VARCHAR,
    manager_id TINYINT
);

INSERT INTO memory.default.employee (employee_id, first_name, last_name, role, manager_id) VALUES
(1, 'Ian', 'Smith', 'CTO', NULL),
(2, 'Alex', 'Johnson', 'Engineer', 1),
(3, 'Umberto', 'Rossi', 'Designer', 1),
(4, 'Darren', 'Poynton', 'CFO', 2),
(5, 'Tim', 'Beard', 'MD APAC', 2),
(6, 'Gemma', 'Dodd', 'COS', 1),
(7, 'Lisa', 'Platten', 'CHR', 6),
(8, 'Stefano', 'Camisaca', 'GM Activation', 2),
(9, 'Andrea', 'Ghibaudi', 'MD NAM', 2),
(10, 'Dan', 'Bolton', 'VP Business Development', 1),
(11, 'Ian', 'James', 'CEO', 4),
(12, 'Alex', 'Jacobson', 'MD EMEA', 2),
(13, 'Umberto', 'Torrielli', 'CSO', 1);
