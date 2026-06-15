USE memory.default;

DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS supplier;

CREATE TABLE supplier (
    supplier_id TINYINT,
    name VARCHAR
);

CREATE TABLE invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

INSERT INTO supplier VALUES
    (CAST(1 AS TINYINT), 'Catering Plus'),
    (CAST(2 AS TINYINT), 'Dave''s Discos'),
    (CAST(3 AS TINYINT), 'Entertainment tonight'),
    (CAST(4 AS TINYINT), 'Ice Ice Baby'),
    (CAST(5 AS TINYINT), 'Party Animals');

INSERT INTO invoice VALUES
    (CAST(5 AS TINYINT), CAST(6000.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 3, current_date))),
    (CAST(1 AS TINYINT), CAST(2000.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 2, current_date))),
    (CAST(1 AS TINYINT), CAST(1500.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 3, current_date))),
    (CAST(2 AS TINYINT), CAST(500.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 1, current_date))),
    (CAST(3 AS TINYINT), CAST(6000.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 3, current_date))),
    (CAST(4 AS TINYINT), CAST(4000.00 AS DECIMAL(8, 2)), last_day_of_month(date_add('month', 6, current_date)));