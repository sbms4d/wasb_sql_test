-- generate_supplier_payment_plans.sql

-- Assume SUPPLIER and INVOICE tables are already created and populated from previous steps.

-- Step 1: SupplierTotalInvoices
-- Calculates the total invoice amount for each supplier.
WITH SupplierTotalInvoices AS (
    SELECT
        supplier_id,
        SUM(invoice_amount) AS total_supplier_invoice_amount
    FROM
        memory.default.INVOICE
    GROUP BY
        supplier_id
),
-- Step 2: InvoiceBasePayments
-- Calculates the number of payment months and a base monthly payment for each invoice,
-- ensuring the base payment is a uniform multiple of 5.
InvoiceBasePayments AS (
    SELECT
        i.supplier_id,
        i.invoice_amount,
        i.due_date,
        -- Calculate the number of full months from the end of the current month to the invoice due date.
        -- Add 1 to include the current month's payment.
        -- Use GREATEST(1, ...) to ensure at least one payment month, even if the invoice is overdue.
        GREATEST(1, DATE_DIFF('month', LAST_DAY_OF_MONTH(CURRENT_DATE), i.due_date) + 1) AS num_payment_months,
        -- Calculate the base monthly payment as the largest multiple of 5
        -- that fits into the average monthly payment for this invoice.
        CAST(FLOOR(i.invoice_amount / GREATEST(1, DATE_DIFF('month', LAST_DAY_OF_MONTH(CURRENT_DATE), i.due_date) + 1) / 5) * 5 AS DECIMAL(8,2)) AS base_payment_multiple_of_5
    FROM
        memory.default.INVOICE i
),
-- Step 3: InvoicePaymentScheduleRaw
-- Generates a raw list of payment events for each invoice for each month it is active.
-- It applies the base_payment_multiple_of_5 for most months, and calculates the remainder for the last month.
InvoicePaymentScheduleRaw AS (
    SELECT
        ibp.supplier_id,
        ibp.invoice_amount,
        ibp.due_date,
        -- Determine the actual payment for the current month offset.
        -- If it's the last payment month for this invoice, calculate the remaining balance.
        -- Otherwise, use the base_payment_multiple_of_5.
        CASE
            WHEN s.month_offset = ibp.num_payment_months - 1 THEN
                -- Ensure the last payment covers the remaining amount,
                -- preventing negative payments or overpayments due to rounding.
                GREATEST(0, ibp.invoice_amount - (ibp.base_payment_multiple_of_5 * (ibp.num_payment_months - 1)))
            ELSE
                ibp.base_payment_multiple_of_5
        END AS monthly_invoice_payment_actual,
        -- Calculate the end-of-month payment date for each installment.
        LAST_DAY_OF_MONTH(DATE_ADD('month', s.month_offset, CURRENT_DATE)) AS payment_date
    FROM
        InvoiceBasePayments ibp
    CROSS JOIN
        -- Generate a sequence of month offsets (0, 1, 2, ... up to num_payment_months - 1).
        -- This covers all months an invoice is actively being paid.
        UNNEST(SEQUENCE(0, ibp.num_payment_months - 1)) AS s(month_offset)
    WHERE
        -- Ensure that the generated payment_date does not exceed the invoice's due_date.
        LAST_DAY_OF_MONTH(DATE_ADD('month', s.month_offset, CURRENT_DATE)) <= ibp.due_date
),
-- Step 4: SupplierMonthlyPayments
-- Aggregates the monthly payments for all invoices belonging to a supplier for a given month.
-- This represents the single payment a supplier receives per month.
SupplierMonthlyPayments AS (
    SELECT
        supplier_id,
        payment_date,
        SUM(monthly_invoice_payment_actual) AS monthly_payment_amount -- Sum the actual payments
    FROM
        InvoicePaymentScheduleRaw
    GROUP BY
        supplier_id,
        payment_date
),
-- Step 5: FinalReport
-- Calculates the cumulative amount paid for each supplier over time.
-- This is crucial for determining the balance outstanding.
FinalReport AS (
    SELECT
        smp.supplier_id,
        smp.payment_date,
        smp.monthly_payment_amount,
        -- Calculate the running sum of monthly payments for each supplier.
        SUM(smp.monthly_payment_amount) OVER (PARTITION BY smp.supplier_id ORDER BY smp.payment_date ASC) AS cumulative_paid_amount,
        sti.total_supplier_invoice_amount
    FROM
        SupplierMonthlyPayments smp
    JOIN
        SupplierTotalInvoices sti ON smp.supplier_id = sti.supplier_id
)
-- Final Step. SELECT statement to produce the desired report.
SELECT
    s.supplier_id,
    s.name AS supplier_name,
    fr.monthly_payment_amount AS payment_amount,
    -- Calculate the balance outstanding after the current month's payment.
    CAST((fr.total_supplier_invoice_amount - fr.cumulative_paid_amount) AS DECIMAL(8,2)) AS balance_outstanding,
    fr.payment_date
FROM
    FinalReport fr
JOIN
    memory.default.SUPPLIER s ON fr.supplier_id = s.supplier_id
ORDER BY
    s.supplier_id,
    fr.payment_date;
