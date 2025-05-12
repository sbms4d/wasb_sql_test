USE memory.default;

-- no negative or zero expenses
SELECT 'expense_values_positive' AS test, COUNT(*) = 0 AS pass
FROM   expense
WHERE  unit_price <= 0 OR quantity <= 0

UNION ALL

-- all invoice amounts positive
SELECT 'invoice_amounts_positive', COUNT(*) = 0
FROM   invoice
WHERE  invoice_amount <= 0;
