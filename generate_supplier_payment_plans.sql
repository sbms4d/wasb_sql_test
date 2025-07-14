
--calculate first invoice date, as well as total amount owed by supplier. Also create an invoice id, for use in calculation of monthly payments
WITH first_invoice AS (
    SELECT
        i.supplier as supplier_id,
        s.name AS supplier_name,
		ROW_NUMBER() OVER (ORDER BY i.supplier,i.invoice_amount,i.due_date) as invoice_id,
		SUM(i.invoice_amount) OVER (PARTITION BY supplier_id) as total_amount,
        i.invoice_amount,
        DATE(DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month' - INTERVAL '1 day') AS first_payment_date,
        i.due_date as last_payment_date,
		i_tmp.month_offset+1 as no_of_payments
	FROM invoice i
    INNER JOIN supplier s ON i.supplier = s.supplier_id
	INNER JOIN invoice_tmp i_tmp on i_tmp.supplier=s.name and i_tmp.invoice_amount=i.invoice_amount

),

--calculate amount per month, and generate sequence of payment dates
amount_per_month AS (
SELECT *,FLOOR(invoice_amount/no_of_payments) AS monthly_payment
,invoice_amount%no_of_payments AS last_payment_remainder
,DATE(generate_series(
    first_payment_date,   -- start_date
    last_payment_date,   -- end_date
    INTERVAL '1 month'
)) as payment_date
FROM first_invoice)

--add remainder to last payment, in case number of payments is not a factor of total amount
,add_remainder AS (
SELECT *,
CASE WHEN ROW_NUMBER() OVER (PARTITION BY invoice_id ORDER BY payment_date DESC) = 1
THEN monthly_payment+last_payment_remainder
ELSE monthly_payment
END AS payment_amount
FROM amount_per_month
),

--calculate total amount per payment, per supplier
monthly_payments AS (
SELECT DISTINCT 
supplier_id,supplier_name
,total_amount
,payment_date
, sum(payment_amount) OVER (PARTITION BY supplier_id,payment_date) as payment_amount 
FROM add_remainder
)

--calculate rolling sum of amount paid to supplier, subtract it from total balance
SELECT supplier_id,supplier_name,payment_amount,
total_amount-sum(payment_amount) OVER (PARTITION BY supplier_id ORDER BY payment_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as balance_outstanding
,payment_date
FROM monthly_payments;
