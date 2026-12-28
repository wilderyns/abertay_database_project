\echo Creating order deletion procedure
CREATE OR REPLACE PROCEDURE delete_order (p_order_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the order exists and hasn't been modified.
    PERFORM
        1
    FROM
        orders
    WHERE
        order_id = p_order_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Order has been modified or no longer exists.';
    END IF;
    -- Remove the products associated with the order.
    DELETE FROM product_order
    WHERE order_id = p_order_id;
    -- Remove the order itself.
    DELETE FROM orders
    WHERE order_id = p_order_id;
END;
$$;

