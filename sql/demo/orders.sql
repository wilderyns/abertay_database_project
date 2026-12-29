\echo Creating customer orders
DO $$
DECLARE
    v_customer_id UUID;
    v_items JSONB;
BEGIN
    FOR i IN 1..500 LOOP
        -- Select a random customer.
        SELECT
            customer_id
        INTO
            STRICT v_customer_id
        FROM
            customers
        ORDER BY
            RANDOM()
        LIMIT 1;
        -- Select between one and five random products.
        SELECT
            JSONB_OBJECT_AGG(product_id, 1 + FLOOR(RANDOM() * 5)::INT)
        INTO
            v_items
        FROM (
            SELECT
                product_id
            FROM
                products
            ORDER BY
                RANDOM()
            LIMIT 1 + FLOOR(RANDOM() * 5)::INT) AS selection;
        -- Create the order with a random date within the last year.
        CALL create_order (v_customer_id, CURRENT_DATE - FLOOR(RANDOM() * 365)::INT, v_items);

    END LOOP;
END;
$$;

