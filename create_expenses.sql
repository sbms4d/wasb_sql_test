USE memory.default;

DROP TABLE IF EXISTS EXPENSE;

CREATE TABLE EXPENSE (
    employee_id TINYINT,
    unit_price DECIMAL(8, 2),
    quantity TINYINT
);

-- Receipt descriptions are intentionally omitted because the required EXPENSE
-- schema has no description or item column.
INSERT INTO EXPENSE (
    employee_id,
    unit_price,
    quantity
)
VALUES
    (CAST(3 AS TINYINT), DECIMAL '6.50', CAST(14 AS TINYINT)),
    (CAST(3 AS TINYINT), DECIMAL '11.00', CAST(20 AS TINYINT)),
    (CAST(3 AS TINYINT), DECIMAL '22.00', CAST(18 AS TINYINT)),
    (CAST(3 AS TINYINT), DECIMAL '13.00', CAST(75 AS TINYINT)),
    (CAST(9 AS TINYINT), DECIMAL '300.00', CAST(1 AS TINYINT)),
    (CAST(4 AS TINYINT), DECIMAL '40.00', CAST(9 AS TINYINT)),
    (CAST(2 AS TINYINT), DECIMAL '17.50', CAST(4 AS TINYINT));
