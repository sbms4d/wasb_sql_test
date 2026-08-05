USE memory.default;

DROP TABLE IF EXISTS memory.default.expense;

CREATE TABLE memory.default.expense (
    employee_id  TINYINT,
    unit_price   DECIMAL(8, 2),
    quantity     TINYINT
);

INSERT INTO memory.default.expense
    (employee_id, unit_price, quantity)
VALUES
    (3, DECIMAL  '6.50',  14),  -- Alex Jacobson:     drinkies.txt
    (3, DECIMAL '11.00',  20),  -- Alex Jacobson:     drinks.txt
    (3, DECIMAL '22.00',  18),  -- Alex Jacobson:     drinkss.txt
    (3, DECIMAL '13.00',  75),  -- Alex Jacobson:     duh_i_think_i_got_too_many.txt
    (9, DECIMAL '300.00',  1),  -- Andrea Ghibaudi:   i_got_lost_on_the_way_home_and_now_im_in_mexico.txt
    (4, DECIMAL  '40.00',  9),  -- Darren Poynton:    ubers.txt
    (2, DECIMAL  '17.50',  4);  -- Umberto Torrielli: we_stopped_for_a_kebabs.txt
