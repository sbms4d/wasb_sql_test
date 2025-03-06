USE memory.default;

DROP TABLE IF EXISTS SUPPLIER;

CREATE TABLE IF NOT EXISTS SUPPLIER (
    supplier_id TINYINT,
    -- Unique supplier identifier
    name VARCHAR -- Supplier name
);

INSERT INTO
    SUPPLIER (supplier_id, name) WITH supplier_names AS (
        SELECT
            *
        FROM
            (
                VALUES
                    ('Party Animals'),
                    ('Catering Plus'),
                    ('Dave''s Discos'),
                    ('Entertainment Tonight'),
                    ('Ice Ice Baby')
            ) AS s (name)
    ),
    supplier_with_id AS (
        SELECT
            ROW_NUMBER() OVER (
                ORDER BY
                    name
            ) AS supplier_id,
            name
        FROM
            supplier_names
    )
SELECT
    supplier_id,
    name
FROM
    supplier_with_id;

DROP TABLE IF EXISTS INVOICE;

CREATE TABLE IF NOT EXISTS INVOICE (
    supplier_id TINYINT,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

-- Insert invoice data: map supplier names to supplier_id and calculate due_date
INSERT INTO
    INVOICE (supplier_id, invoice_amount, due_date) WITH suppliers AS (
        SELECT
            supplier_id,
            name
        FROM
            SUPPLIER
    ),
    raw_invoices AS (
        -- Raw invoice data from /invoices_due/*.txt: (company_name, invoice_amount, due_months)
        SELECT
            *
        FROM
            (
                VALUES
                    ('Party Animals', 6000.00, 3),
                    ('Catering Plus', 2000.00, 2),
                    ('Catering Plus', 1500.00, 3),
                    ('Dave''s Discos', 500.00, 1),
                    ('Entertainment Tonight', 6000.00, 3),
                    ('Ice Ice Baby', 4000.00, 6)
            ) AS inv (company_name, invoice_amount, due_months)
    ),
    invoices_with_ids AS (
        SELECT
            s.supplier_id,
            inv.invoice_amount,
            inv.due_months
        FROM
            raw_invoices inv
            JOIN suppliers s ON inv.company_name = s.name
    ),
    invoices_with_date AS (
        SELECT
            supplier_id,
            invoice_amount,
            LAST_DAY_OF_MONTH (DATE_ADD ('month', due_months, CURRENT_DATE)) AS due_date
        FROM
            invoices_with_ids
    )
SELECT
    supplier_id,
    invoice_amount,
    due_date
FROM
    invoices_with_date;