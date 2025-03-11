USE MEMORY.DEFAULT;

-- Create SUPPLIER table
CREATE TABLE IF NOT EXISTS SUPPLIER AS (
    WITH SUPPLIER_NAMES AS (
        SELECT DISTINCT company_name
        FROM (
            VALUES
                ('Party Animals', 6000, 3),
                ('Catering Plus', 2000, 2),
                ('Catering Plus', 1500, 3),
                ('Dave''s Discos', 500, 1),
                ('Entertainment tonight', 6000, 3),
                ('Ice Ice Baby', 4000, 6)
        ) AS invoices_due(company_name, invoice_amount, due_date)
    ),
    SUPPLIER_ASSIGNING_IDS_BY_ORDER AS (
        SELECT
            ROW_NUMBER() OVER (ORDER BY company_name) AS supplier_id,
            company_name
        FROM SUPPLIER_NAMES
    )
    SELECT
        CAST(supplier_id AS TINYINT) AS supplier_id,
        CAST(company_name AS VARCHAR) AS name
    FROM SUPPLIER_ASSIGNING_IDS_BY_ORDER
);

-- Create INVOICE table
CREATE TABLE IF NOT EXISTS INVOICE AS (
    WITH INVOICES_DUE (company_name, invoice_amount, invoice_date) AS (
        VALUES
            ('Party Animals', 6000, 3),
            ('Catering Plus', 2000, 2),
            ('Catering Plus', 1500, 3),
            ('Dave''s Discos', 500, 1),
            ('Entertainment tonight', 6000, 3),
            ('Ice Ice Baby', 4000, 6)
    ),
    INVOICE_WITH_SUPPLIER_IDS AS (
        SELECT
            S.supplier_id,
            I.invoice_amount,
            I.invoice_date
        FROM
            INVOICES_DUE I
        INNER JOIN
            SUPPLIER S
        ON
            I.company_name = S.name
    )
    SELECT
        CAST(supplier_id AS TINYINT) AS supplier_id,
        CAST(invoice_amount AS DECIMAL(8, 2)) AS invoice_amount,
        LAST_DAY_OF_MONTH(DATE_ADD('MONTH', invoice_date, CURRENT_DATE)) AS due_date
    FROM INVOICE_WITH_SUPPLIER_IDS
);