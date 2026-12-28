\echo Creating customer deletion procedure
CREATE OR REPLACE PROCEDURE delete_customer (p_customer_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the customer exists and hasn't been modified.
    PERFORM
        1
    FROM
        customers
    WHERE
        customer_id = p_customer_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Customer has been modified or no longer exists.';
    END IF;
    -- Preserve customer order history.
    IF EXISTS (
        SELECT
            1
        FROM
            orders
        WHERE
            customer_id = p_customer_id) THEN
    RAISE EXCEPTION 'Customer has associated orders.';
END IF;

            DELETE FROM customers
            WHERE customer_id = p_customer_id;
END;
$$;

