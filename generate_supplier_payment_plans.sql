-- Generate monthly payment plan for suppliers
-- Creates a payment schedule showing monthly payments to fully pay invoices before due dates

WITH supplier_totals AS (
    -- Calculate total owed per supplier and months until furthest due date
    SELECT 
        s.supplier_id,
        s.name as supplier_name,
        SUM(i.invoice_ammount) as total_owed,
        MAX(i.due_date) as final_due_date,
        CAST(MONTH(MAX(i.due_date)) - MONTH(CURRENT_DATE) + 
             (YEAR(MAX(i.due_date)) - YEAR(CURRENT_DATE)) * 12 AS INTEGER) as months_to_pay
    FROM memory.default.SUPPLIER s
    INNER JOIN memory.default.INVOICE i ON s.supplier_id = i.supplier_id
    GROUP BY s.supplier_id, s.name
),
payment_months AS (
    -- Generate sequence of payment months for each supplier
    SELECT 
        supplier_id,
        supplier_name,
        total_owed,
        months_to_pay,
        month_num
    FROM supplier_totals
    CROSS JOIN UNNEST(SEQUENCE(1, GREATEST(months_to_pay, 1))) AS t(month_num)
),
payments AS (
    -- Calculate payment amount and balance for each month
    SELECT 
        supplier_id,
        supplier_name,
        CASE 
            WHEN month_num < months_to_pay THEN ROUND(total_owed / months_to_pay, 2)
            ELSE total_owed - (ROUND(total_owed / months_to_pay, 2) * (months_to_pay - 1))
        END as payment_amount,
        total_owed - (ROUND(total_owed / months_to_pay, 2) * (month_num - 1)) as balance_before,
        month_num,
        LAST_DAY_OF_MONTH(DATE_ADD('month', month_num - 1, CURRENT_DATE)) as payment_date_actual
    FROM payment_months
)
SELECT 
    supplier_id,
    supplier_name,
    payment_amount,
    balance_before - payment_amount as balance_outstanding,
    CASE 
        WHEN month_num = 1 THEN 'End of this month'
        WHEN month_num = 2 THEN 'End of next month'
        ELSE 'End of the month after'
    END as payment_date
FROM payments
ORDER BY supplier_id, month_num;
