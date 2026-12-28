\echo Creating product deletion procedure
CREATE OR REPLACE PROCEDURE delete_product (p_product_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the product exists and hasn't been modified.
    PERFORM
        1
    FROM
        products
    WHERE
        product_id = p_product_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product has been modified or no longer exists.';
    END IF;
    -- Preserve order history.
    IF EXISTS (
        SELECT
            1
        FROM
            product_order
        WHERE
            product_id = p_product_id) THEN
    RAISE EXCEPTION 'Product has associated orders.';
END IF;
            -- Check for remaining stock.
            IF EXISTS (
                SELECT
                    1
                FROM
                    inventory
                WHERE
                    product_id = p_product_id
                    AND quantity > 0) THEN
            RAISE EXCEPTION 'Product still has stock in one or more warehouses.';
END IF;
            -- Remove empty inventory records.
            DELETE FROM inventory
            WHERE product_id = p_product_id
                AND quantity = 0;

            DELETE FROM products
            WHERE product_id = p_product_id;
END;
$$;

