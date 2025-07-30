USE memory.default;

CREATE TABLE INVOICE (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

CREATE TABLE SUPPLIER (
    supplier_id TINYINT,
    name VARCHAR
);

INSERT INTO SUPPLIER
SELECT
    ROW_NUMBER() OVER (ORDER BY name) AS supplier_id,
    name
FROM (
VALUES
    ('Party Animals'),
    ('Catering Plus'),
    ('Dave''s Discos'),
    ('Entertainment tonight'),
    ('Ice Ice Baby')
) AS t (name);

INSERT INTO INVOICE
SELECT
    supplier_id,
    invoice_amount,
    LAST_DAY_OF_MONTH(DATE_ADD('MONTH', months, CURRENT_DATE)) AS due_date
FROM (
VALUES
    (5, 6000, 3),
    (1, 2000, 2),
    (1, 1500, 3),
    (2, 500, 1),
    (3, 6000, 3),
    (4, 4000, 6)
    ) AS t (supplier_id, invoice_amount, months);