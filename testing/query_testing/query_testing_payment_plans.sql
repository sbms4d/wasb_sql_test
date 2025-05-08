-- ==================================
-- QUERY TESTING: payment_plans
-- ==================================

-- Validate sum of payments equals the expected total
WITH supplier_invoice_totals AS (
    -- Calculate total invoice amount for each supplier
    SELECT 
        supplier_id,
        SUM(invoice_amount) AS expected_total
    FROM INVOICE
    GROUP BY supplier_id
),
supplier_payment_totals AS (
    -- Calculate total payments for each supplier from our view
    SELECT
        supplier_id,
        SUM(payment_amount) AS actual_total
    FROM payment_plans
    GROUP BY supplier_id
)
SELECT
    'Payment Total Test' AS test_name,
    e.supplier_id,
    e.expected_total,
    a.actual_total,
    ABS(e.expected_total - a.actual_total) AS difference,
    -- Allow for tiny rounding differences
    CASE WHEN ABS(e.expected_total - a.actual_total) <= 0.01 THEN 'PASS' ELSE 'FAIL' END AS result
FROM supplier_invoice_totals e
JOIN supplier_payment_totals a ON e.supplier_id = a.supplier_id
ORDER BY e.supplier_id;