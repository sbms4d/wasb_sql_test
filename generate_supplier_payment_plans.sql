WITH invoice_aggregated AS ( -- Agggregate payments per supplier and due date
    SELECT
        supplier_id,
        due_date,
        -- Calculate total invoice amount per supplier and due date
        sum(invoice_amount)
            OVER (PARTITION BY supplier_id, due_date)
            AS invoices_total_due_date,
        sum(invoice_amount)
            OVER (PARTITION BY supplier_id)
            AS invoices_total_per_supplier
    FROM memory.default.invoice
),

installment_per_invoice AS ( -- Calculate installment for 1 month
    SELECT
        supplier_id,
        due_date,
        -- Calculate installment per each invoice by
        -- dividing total invoice amount by the number of month until due date
        invoices_total_due_date
        / (
            (
                date_diff(
                    'MONTH',
                    date_add('MONTH', 1, date_trunc('month', current_date)), -- Start from next month not current to match results with example
                    date_trunc('month', due_date)
                )
            )
            + 1
        ) AS installment_per_due_date
    FROM invoice_aggregated
),

-- Generate months in which installment is paid
installment_per_invoice_per_month AS (
    SELECT
        i.supplier_id,
        i.due_date,
        i.installment_per_due_date,
        payment_month
    FROM installment_per_invoice AS i
    CROSS JOIN
    -- Explode due date into months between next month and due date
        unnest(
            sequence(
                date_add('MONTH', 1, date_trunc('month', current_date)),
                date_trunc('month', due_date),
                INTERVAL '1' MONTH
            )
        )
),

total_installment_per_month AS ( -- Aggregate installments
    SELECT
        supplier_id,
        payment_month,
        sum(installment_per_due_date) AS payment_amount
    FROM installment_per_invoice_per_month
    GROUP BY supplier_id, payment_month
),

balance_outstanding_calculated AS ( -- Calculate balance outstanding per month
    SELECT DISTINCT
        t1.supplier_id,
        s.name AS supplier_name,
        t1.payment_amount,
        t1.payment_month AS payment_date,
        -- Sum of all payments that will be paid in the future
        coalesce(
            sum(t2.payment_amount)
                OVER (PARTITION BY t1.supplier_id, t1.payment_month),
            0
        ) AS balance_outstanding
    FROM total_installment_per_month AS t1
    LEFT JOIN
        total_installment_per_month AS t2
        ON
            t1.supplier_id = t2.supplier_id
            AND t1.payment_month < t2.payment_month -- Future payments
    LEFT JOIN memory.default.supplier AS s ON t1.supplier_id = s.supplier_id
)

SELECT
    supplier_id,
    supplier_name,
    payment_amount,
    balance_outstanding,
    payment_date
FROM balance_outstanding_calculated;
