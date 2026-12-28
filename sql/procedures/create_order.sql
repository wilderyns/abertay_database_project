\echo Creating order creation procedure
CREATE OR REPLACE PROCEDURE create_order (p_customer_id UUID, p_order_date DATE, p_items JSONB)
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_id UUID;
BEGIN
    -- Ensure at least one product has been selected.
    IF p_items IS NULL OR JSONB_TYPEOF(p_items) <> 'object' OR p_items = '{}'::JSONB THEN
        RAISE EXCEPTION 'Select at least one product.'
            USING ERRCODE = 'P2001';
    END IF;
    -- Validate product quantities.
    IF EXISTS (
        SELECT
            1
        FROM
            JSONB_EACH_TEXT(p_items)
        WHERE
            value IS NULL
            OR value !~ '^[1-9][0-9]{0,9}$') THEN
    RAISE EXCEPTION 'One or more quantities are invalid.'
        USING ERRCODE = 'P2002';
END IF;
    -- Create the order and retain its UUID.
    INSERT INTO orders (customer_id, order_date)
        VALUES (p_customer_id, p_order_date)
    RETURNING
        order_id
    INTO
        v_order_id;
    -- Associate each selected product with the order.
    INSERT INTO product_order (order_id, product_id, quantity)
    SELECT
        v_order_id,
        key::UUID,
        value::NUMERIC
    FROM
        JSONB_EACH_TEXT(p_items);
END;
$$;

