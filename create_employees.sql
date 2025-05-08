USE memory.default;

-- EMPLOYEE table definition
CREATE TABLE EMPLOYEE (
    employee_id TINYINT NOT NULL,
    first_name VARCHAR,
    last_name VARCHAR,
    job_title VARCHAR,
    manager_id TINYINT
);

-- Populate EMPLOYEE table with manual data from hr/employee_index.csv
INSERT INTO EMPLOYEE SELECT * FROM brz_employees
;
