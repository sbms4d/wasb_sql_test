CREATE TABLE TEMP_INVOICE (
    company_name VARCHAR,
    invoice_amount DECIMAL(8, 2),
    due_date VARCHAR
);

INSERT INTO INVOICE VALUES ('Party Animals', 6000, '3 months from now'),
INSERT INTO INVOICE VALUES ('Catering Plus', 2000, '2 months from now'),
INSERT INTO INVOICE VALUES ('Catering Plus', 1500, '3 months from now'),
INSERT INTO INVOICE VALUES ('Dave's Discos', 500, '1 month from now'),
INSERT INTO INVOICE VALUES ('Entertainment tonight', 6000, '3 months from now'),
INSERT INTO INVOICE VALUES ('Ice Ice Baby', 4000, '6 months from now');

CREATE TABLE INVOICE (
    company_name VARCHAR,
    invoice_amount DECIMAL(8, 2),
    due_date DATE
);

INSERT INTO INVOICE (company_name, invoice_amount, due_date)
SELECT
    t.company_name,
    t.invoice_amount,
    DATE_TRUNC('month', CURRENT_DATE + INTERVAL CAST(REGEXP_EXTRACT(t.due_in_text, '\\d+') AS INTEGER) MONTH) + INTERVAL '1' MONTH - INTERVAL '1' DAY AS due_date
FROM TEMP_INVOICE t
