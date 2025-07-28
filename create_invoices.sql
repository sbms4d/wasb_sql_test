CREATE TABLE memory.default.supplier AS
WITH sorted_suppliers AS (
    SELECT
        name,
        -- Assigning a unique ID based on alphabetical order
        ROW_NUMBER() OVER (ORDER BY name) AS supplier_id
    FROM (
        VALUES -- List of suppliers from finance/invoices_due invoices
        ('Party Animals'),
        ('Catering Plus'),
        ('Dave''s Discos'),
        ('Entertainment tonight'),
        ('Ice Ice Baby')
    )
)

SELECT
    CAST(supplier_id AS TINYINT) AS supplier_id,
    name
FROM sorted_suppliers;


CREATE TABLE memory.default.invoice AS
WITH transformed_invoices AS (
    SELECT
        supplier.supplier_id,
        t.invoice_amount,
        /* Calculating due date based on the number of months from the current date
         The due date is the last day of the month that is 'due months' from now */
        LAST_DAY_OF_MONTH(
            DATE_ADD(
                'MONTH', t.due_months, DATE_TRUNC('MONTH', CURRENT_DATE)
            )

        ) AS due_date
    FROM
        (
            VALUES ('Party Animals', 6000, 3),
            ('Catering Plus', 2000, 2),
            ('Catering Plus', 1500, 3),
            ('Dave''s Discos', 500, 1),
            ('Entertainment tonight', 6000, 3),
            ('Ice Ice Baby', 4000, 6)
        ) AS t (supplier_name, invoice_amount, due_months)
    LEFT JOIN memory.default.supplier ON t.supplier_name = supplier.name
)

SELECT
    supplier_id,
    CAST(invoice_amount AS DECIMAL(8, 2)) AS invoice_amount,
    due_date
FROM transformed_invoices;
