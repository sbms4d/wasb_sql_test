USE memory.default;
--first, we create a list of all payments - amount and date
--ten we aggregate by date of payment
--add the end window functions to get cumulative sum and amount left to be paid
WITH RECURSIVE installments(supplier_id, num_of_installments_left, payment, due_date) AS (
    SELECT
        i.supplier_id,
        date_diff('month', last_day_of_month(current_date), i.due_date) AS num_of_installments_left,
        i.invoice_ammount / (date_diff('month', last_day_of_month(current_date), i.due_date) + 1),
        last_day_of_month(current_date) AS due_date
    FROM invoice i

    UNION ALL

    SELECT
        supplier_id,
        num_of_installments_left - 1,
        payment,
        due_date + interval '1' month
    FROM installments
    WHERE num_of_installments_left > 0
)
SELECT
    supplier_id,
    supplier_name,
    payment,
    SUM(payment) OVER (PARTITION BY supplier_name) -
    SUM(payment) OVER (
        PARTITION BY supplier_name
        ORDER BY payment_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS balance_outstanding,
    payment_date
FROM (
SELECT
    i.supplier_id,
    s.supplier_name,
    i.due_date as payment_date,
    SUM(i.payment) AS payment
FROM installments i
JOIN (
    SELECT
        RANK() OVER (ORDER BY company_name ASC) AS supplier_id,
        company_name AS supplier_name
    FROM (
        SELECT DISTINCT company_name FROM invoice_raw
    )
) s ON i.supplier_id = s.supplier_id
GROUP BY i.supplier_id, s.supplier_name, i.due_date
) payments
ORDER BY supplier_id, payment_date;