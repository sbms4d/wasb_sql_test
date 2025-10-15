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

-- Insert test employees
-- Cycle: 1 → 2 → 3 → 1
-- No cycle: 4 → 5 → NULL
INSERT INTO employee (employee_id, first_name, last_name, job_title, manager_id) VALUES
(1, 'Alice', 'A', 'Engineer', 2),
(2, 'Bob', 'B', 'Engineer', 3),
(3, 'Charlie', 'C', 'Engineer', 1),
(4, 'Dana', 'D', 'Analyst', 5),
(5, 'Eve', 'E', 'Manager', NULL);


-- expected output
-- employee_id | loop
---------------+-------
--           1 | 1,2,3
--           2 | 2,3,1
--           3 | 3,1,2