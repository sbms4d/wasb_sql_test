USE memory.default;

-- EXPENSE table definition
CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Populate EXPENSE table with data from brz_expenses and employee IDs from EMPLOYEE dimension table.
INSERT INTO EXPENSE 
    SELECT 
        emp.employee_id AS employee_id
        , exp_t.unit_price AS unit_price
        , exp_t.quantity AS quantity
    FROM brz_expenses AS exp_t
    INNER JOIN EMPLOYEE AS emp
        ON lower(exp_t.employee_full_name) = lower(concat(emp.first_name, ' ', emp.last_name))
;

