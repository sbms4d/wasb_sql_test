--run in postgres DB
CREATE TABLE IF NOT EXISTS employee (
  employee_id SMALLINT,
  first_name VARCHAR,
  last_name VARCHAR,
  job_title VARCHAR,
  manager_id SMALLINT
);

--read csv file from directory
COPY employee FROM '/home/hr/employee_index.csv' DELIMITER ',' CSV HEADER;