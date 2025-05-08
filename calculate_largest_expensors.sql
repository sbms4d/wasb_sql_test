USE memory.default;

-- List of employees that expended more than 1000 units with their manager information.
CREATE OR REPLACE VIEW largest_expensors AS (
    SELECT  
        emp.employee_id
        , concat(emp.first_name, ' ', emp.last_name) AS employee_name
        , emp.manager_id
        , concat(man.first_name, ' ', man.last_name) AS manager_name
        , sum(exp.unit_price * exp.quantity) AS total_expensed_amount
    FROM EMPLOYEE AS emp
    INNER JOIN EXPENSE AS exp
        ON emp.employee_id = exp.employee_id
    LEFT JOIN EMPLOYEE AS man
        ON man.employee_id = emp.manager_id
    GROUP BY
        emp.employee_id
        , concat(emp.first_name, ' ', emp.last_name)
        , emp.manager_id
        , concat(man.first_name, ' ', man.last_name)
    HAVING sum(exp.unit_price * exp.quantity) > 1000
);

SELECT * FROM largest_expensors ORDER BY total_expensed_amount DESC;