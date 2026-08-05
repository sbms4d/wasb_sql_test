USE memory.default;

DROP TABLE IF EXISTS memory.default.invoice;
DROP TABLE IF EXISTS memory.default.supplier;

CREATE TABLE memory.default.supplier (
    supplier_id  TINYINT,
    name         VARCHAR
);

-- Suppliers assigned IDs in case-insensitive alphabetical order of name.
INSERT INTO memory.default.supplier (supplier_id, name)
VALUES
    (1, 'Catering Plus'),
    (2, 'Dave''s Discos'),
    (3, 'Entertainment tonight'),
    (4, 'Ice Ice Baby'),
    (5, 'Party Animals');

CREATE TABLE memory.default.invoice (
    supplier_id      TINYINT,
    invoice_ammount  DECIMAL(8, 2),
    due_date         DATE
);

-- Due dates computed as the last day of the month N months from today.
-- "N months from now" means the month-end N calendar months after current_date.
INSERT INTO memory.default.invoice (supplier_id, invoice_ammount, due_date)
VALUES
    (1, DECIMAL '2000.00', last_day_of_month(date_add('month', 2, current_date))),  -- brilliant_bottles.txt
    (1, DECIMAL '1500.00', last_day_of_month(date_add('month', 3, current_date))),  -- crazy_catering.txt
    (2, DECIMAL  '500.00', last_day_of_month(date_add('month', 1, current_date))),  -- disco_dj.txt
    (3, DECIMAL '6000.00', last_day_of_month(date_add('month', 3, current_date))),  -- excellent_entertainment.txt
    (4, DECIMAL '4000.00', last_day_of_month(date_add('month', 6, current_date))),  -- fantastic_ice_sculptures.txt
    (5, DECIMAL '6000.00', last_day_of_month(date_add('month', 3, current_date)));  -- awesome_animals.txt
