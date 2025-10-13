USE memory.default;

/*
In real world, creating a table would not be so trivial (perhaps only for really small or manually created use-cases).
Another option on how to load data (from .csv, .parquet, etc.) would be to connect to an external location such as S3 or GCS or even
local file system and load from there.

As I have time constraint on this task, I've decided to manually load data.
*/
CREATE TABLE IF NOT EXISTS EMPLOYEE (
    employee_id     TINYINT,
    first_name      VARCHAR,
    last_name       VARCHAR,
    job_title       VARCHAR,
    manager_id      TINYINT
);

-- Data as shown in hr/employee_index.csv
INSERT INTO EMPLOYEE VALUES
    (1, 'Ian', 'James', 'CEO', 4),
    (2, 'Umberto', 'Torrielli', 'CSO', 1),
    (3, 'Alex', 'Jacobson', 'MD EMEA', 2),
    (4, 'Darren', 'Poynton', 'CFO', 2),
    (5, 'Tim', 'Beard', 'MD APAC', 2),
    (6, 'Gemma', 'Dodd', 'COS', 1),
    (7, 'Lisa', 'Platten', 'CHR', 6),
    (8, 'Stefano', 'Camisaca', 'GM Activation', 2),
    (9, 'Andrea', 'Ghibaudi', 'MD NAM', 2);