CREATE SCHEMA IF NOT EXISTS finance;
SET search_path = finance;

CREATE TABLE IF NOT EXISTS EMPLOYEE (
exployee_id TINYINT,
manager_id TINYINT,
first_name VARCHAR(100),
last_name VARCHAR(100)
);
