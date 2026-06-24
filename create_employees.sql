USE memory.default;

CREATE TABLE IF NOT EXISTS employee (
    employee_id TINYINT,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

INSERT INTO employee VALUES (1, 'Ian', 'James', 'CEO', 4);
INSERT INTO employee VALUES (2, 'Umberto', 'Torrielli', 'CSO', 1);
INSERT INTO employee VALUES (3, 'Alex', 'Jacobson', 'MD EMEA', 2);
INSERT INTO employee VALUES (4, 'Darren', 'Poynton', 'CFO', 2);
INSERT INTO employee VALUES (5, 'Tim', 'Beard', 'MD APAC', 2);
INSERT INTO employee VALUES (6, 'Gemma', 'Dodd', 'COS', 1);
INSERT INTO employee VALUES (7, 'Lisa', 'Platten', 'CHR', 6);
INSERT INTO employee VALUES (8, 'Stefano', 'Camisaca', 'GM Activation', 2);
INSERT INTO employee VALUES (9, 'Andrea', 'Ghibaudi', 'MD NAM', 2);