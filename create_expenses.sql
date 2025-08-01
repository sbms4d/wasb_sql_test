USE memory.default;

--Let's first create table and inserts for the data, disregarding Items desciption as it is not needed moving forward

CREATE TABLE if NOT EXISTS expense_employee_full_name (
  employee_name VARCHAR(100),
  unit_price DECIMAL(8, 2),
  quantity TINYINT
);

INSERT INTO expense_employee_full_name (employee_name, unit_price, quantity) VALUES
('Alex Jacobson', 6.50, 14),
('Alex Jacobson', 11.00, 20),
('Alex Jacobson', 22.00, 18),
('Alex Jacobson', 13.00, 75),
('Andrea Ghibaudi', 300.00, 1),
('Darren Poynton', 40.00, 9),
('Umberto Torrielli', 17.50, 4);


CREATE TABLE if NOT EXISTS expense (
  employee_id TINYINT,
  unit_price DECIMAL(8, 2),
  quantity TINYINT
);

-- Now we'll fill out expense table getting employee id's from employee table based on their fist and last name (assume here that employee first and last name are one word)
INSERT INTO expense
SELECT emp.employee_id, ex.unit_price, ex.quantity
FROM expense_employee_full_name ex
JOIN  employee emp on emp.first_name = split(ex.employee_name, ' ')[1] and emp.last_name = split(ex.employee_name, ' ')[2]