DROP TABLE IF EXISTS memory.default.invoice;
DROP TABLE IF EXISTS memory.default.supplier;

CREATE TABLE memory.default.supplier (
    supplier_id TINYINT,
    name VARCHAR
);

-- IDs follow the alphabetical order of the source company names.
INSERT INTO memory.default.supplier (supplier_id, name)
VALUES
    (CAST(1 AS TINYINT), 'Catering Plus'),
    (CAST(2 AS TINYINT), 'Dave''s Discos'),
    (CAST(3 AS TINYINT), 'Entertainment tonight'),
    (CAST(4 AS TINYINT), 'Ice Ice Baby'),
    (CAST(5 AS TINYINT), 'Party Animals');

CREATE TABLE memory.default.invoice (
    supplier_id TINYINT,
    invoice_ammount DECIMAL(8, 2),
    due_date DATE
);

INSERT INTO memory.default.invoice (supplier_id, invoice_ammount, due_date)
VALUES
    (CAST(5 AS TINYINT), DECIMAL '6000.00',
        last_day_of_month(date_add('month', 3, current_date))),
    (CAST(1 AS TINYINT), DECIMAL '2000.00',
        last_day_of_month(date_add('month', 2, current_date))),
    (CAST(1 AS TINYINT), DECIMAL '1500.00',
        last_day_of_month(date_add('month', 3, current_date))),
    (CAST(2 AS TINYINT), DECIMAL '500.00',
        last_day_of_month(date_add('month', 1, current_date))),
    (CAST(3 AS TINYINT), DECIMAL '6000.00',
        last_day_of_month(date_add('month', 3, current_date))),
    (CAST(4 AS TINYINT), DECIMAL '4000.00',
        last_day_of_month(date_add('month', 6, current_date)));
