USE memory.default;

CREATE OR REPLACE VIEW payment_plans AS ( SELECT * FROM (
    -- Get information from INVOICE table and calculate remaining_months and total_payment for each invoice.
    WITH invoices_cte AS (
        SELECT
            inv.supplier_id 
            , sup.name as supplier_name
            , inv.invoice_amount
            , inv.due_date
            , date_diff('month', now(), inv.due_date) + 1 AS remaining_months
            , sum(inv.invoice_amount) over (partition by inv.supplier_id) AS total_payment
        FROM INVOICE AS inv
        LEFT JOIN SUPPLIER AS sup
            on sup.supplier_id = inv.supplier_id
    ),
    -- Calculate the payment structure for each invoice.
    payments_cte AS (
        SELECT
            inv.supplier_id
            , inv.supplier_name
            , inv.invoice_amount / inv.remaining_months AS monthly_payment_amount
            , last_day_of_month(date_add('month', remaining_months_list, now())) AS payment_date 
            , inv.total_payment
        FROM invoices_cte AS inv
        CROSS JOIN unnest(sequence(0, inv.remaining_months - 1)) AS t(remaining_months_list)
    ),
    -- Aggregate the payments for each invoice in case more than one invoice is for the same supplier.
    aggregate_payments_cte AS (
        SELECT 
            supplier_id
            , supplier_name
            , sum(monthly_payment_amount) AS payment_amount
            , payment_date
            , total_payment
        FROM payments_cte
        group by supplier_id, supplier_name, payment_date, total_payment
    )

    -- Show results while calculating the balance after each payment.
    SELECT DISTINCT
        pay.supplier_id
        , pay.supplier_name
        , pay.payment_amount
        , (pay.total_payment - sum(pay.payment_amount) over (partition by supplier_id order by payment_date)) AS balance_outstanding
        , pay.payment_date
    FROM aggregate_payments_cte AS pay
));

SELECT * FROM payment_plans ORDER BY supplier_id, supplier_name, payment_date;
