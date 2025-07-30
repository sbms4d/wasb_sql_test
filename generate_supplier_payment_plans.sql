USE memory.default;

WITH months_cte AS (
    SELECT
        LAST_DAY_OF_MONTH(DATE_ADD('month', n, DATE_TRUNC('month', DATE_ADD('month', 1, CURRENT_DATE)))) AS month
    FROM UNNEST(SEQUENCE(0, 12)) AS t(n)
),
payment_plan AS (
    SELECT
        s.name AS supplier_name,
        m.month,
        ROUND(i.invoice_ammount / (DATE_DIFF('month', DATE_TRUNC('month', LAST_DAY_OF_MONTH(DATE_ADD('month', 1, CURRENT_DATE))), DATE_TRUNC('month', i.due_date)) + 1), 2) AS monthly_payment
    FROM invoice i
    JOIN supplier s ON i.supplier_id = s.supplier_id
    JOIN months_cte m ON m.month BETWEEN LAST_DAY_OF_MONTH(DATE_ADD('month', 1, CURRENT_DATE)) AND i.due_date
)
SELECT
    supplier_name,
    month AS payment_date,
    SUM(monthly_payment)
FROM payment_plan
GROUP BY supplier_name, month
ORDER BY supplier_name, payment_date;