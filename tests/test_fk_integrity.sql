-- FK integrity: expense → employee, invoice → supplier
USE memory.default;

SELECT 'expense_employee_fk' AS test, COUNT(*) = 0 AS pass
FROM expense e
LEFT JOIN employee emp ON emp.employee_id = e.employee_id
WHERE emp.employee_id IS NULL

UNION ALL

SELECT 'invoice_supplier_fk', COUNT(*) = 0
FROM invoice i
LEFT JOIN supplier s ON s.supplier_id = i.supplier_id
WHERE s.supplier_id IS NULL;
