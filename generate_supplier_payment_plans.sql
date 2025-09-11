WITH 
payment_amount AS
(
	SELECT supplier_id, due_date AS payment_date, SUM(invoice_amount) AS payment_amount 
    FROM invoice
    GROUP BY supplier_id, due_date
)
SELECT pa.supplier_id, s.supplier_name, pa.payment_amount, 
       SUM(pa.payment_amount) OVER (PARTITION BY pa.supplier_id ORDER BY payment_date DESC) AS balance_outstanding,
       pa.payment_date
FROM payment_amount AS pa
LEFT JOIN supplier AS s 
ON pa.supplier_id = s.supplier_id
ORDER BY pa.supplier_id ASC ,payment_date ASC;