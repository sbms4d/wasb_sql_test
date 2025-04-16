-- This query retrieves all expenses for a specific employee
-- It joins the EXPENSE table with the EMPLOYEE table to get complete information
-- This provides visibility into employee spending patterns
-- It also shows who approved each expense for accountability purposes

USE memory.default;

SELECT
    e.expense_id,
    e.employee_id,
    emp.first_name,
    emp.last_name,
    e.amount,
    e.description,
    e.date,
    e.approved_by,
    approver.first_name as approver_first_name,
    approver.last_name as approver_last_name
FROM EXPENSE e
JOIN EMPLOYEE emp ON e.employee_id = emp.employee_id
LEFT JOIN EMPLOYEE approver ON e.approved_by = approver.employee_id
WHERE e.employee_id = 1;  -- We can replace with the employee ID based on which we want to check!