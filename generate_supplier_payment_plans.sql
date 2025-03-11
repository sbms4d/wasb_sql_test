WITH SupplierInvoices AS (
    SELECT
        s.supplier_id,
        s.name AS supplier_name,
        SUM(i.invoice_amount) AS total_invoice_amount,
        MAX(i.due_date) AS max_due_date
    FROM
        SUPPLIER s
    INNER JOIN
        INVOICE i
    ON
        s.supplier_id = i.supplier_id
    GROUP BY
        s.supplier_id, s.name
),

-- Generate payment schedule for each supplier
PaymentSchedule AS (
    SELECT
        si.supplier_id,
        si.supplier_name,
        si.total_invoice_amount,
        si.max_due_date,
        -- Calculate the number of months until the due date
        DATE_DIFF('MONTH', CURRENT_DATE, si.max_due_date) AS months_until_due,
        -- Calculate the monthly payment amount (equal installments except the last one)
        FLOOR(si.total_invoice_amount / DATE_DIFF('MONTH', CURRENT_DATE, si.max_due_date)) AS monthly_payment_amount,
        -- Calculate the remaining amount for the last payment
        si.total_invoice_amount - (FLOOR(si.total_invoice_amount / DATE_DIFF('MONTH', CURRENT_DATE, si.max_due_date)) * (DATE_DIFF('MONTH', CURRENT_DATE, si.max_due_date) - 1)) AS final_payment_amount
    FROM
        SupplierInvoices si
),

-- Generate payment dates and amounts
Payments AS (
    SELECT
        ps.supplier_id,
        ps.supplier_name,
        ps.total_invoice_amount,
        -- Payment amount: equal installments except the last one
        CASE
            WHEN n.n < ps.months_until_due - 1 THEN ps.monthly_payment_amount
            ELSE ps.final_payment_amount
        END AS payment_amount,
        -- Payment date: end of each month
        LAST_DAY_OF_MONTH(DATE_ADD('MONTH', n.n, CURRENT_DATE)) AS payment_date,
        -- Balance to pay: total invoice amount minus cumulative payments
        ps.total_invoice_amount - SUM(CASE
            WHEN n.n < ps.months_until_due - 1 THEN ps.monthly_payment_amount
            ELSE ps.final_payment_amount
        END) OVER (PARTITION BY ps.supplier_id ORDER BY n.n) AS balance_to_pay
    FROM
        PaymentSchedule ps
    CROSS JOIN
        UNNEST(SEQUENCE(0, ps.months_until_due - 1)) AS n(n)
)

-- Final output
SELECT
    supplier_id,
    supplier_name,
    payment_amount,
    balance_to_pay,
    payment_date
FROM
    Payments
ORDER BY
    supplier_id, payment_date;