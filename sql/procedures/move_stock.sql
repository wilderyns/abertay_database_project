\echo Creating stock movement procedure
CREATE OR REPLACE PROCEDURE move_stock (p_action TEXT, p_product UUID, p_warehouse UUID, p_quantity NUMERIC, p_destination UUID)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Stock quantities must be positive whole numbers.
    IF p_quantity IS NULL OR p_quantity <= 0 OR p_quantity > 9999999999 OR p_quantity <> TRUNC(p_quantity) THEN
        RAISE EXCEPTION 'Quantity must be a positive whole number.'
            USING ERRCODE = '22023';
    END IF;
    -- Validate the requested operation.
    IF p_action IS NULL OR p_action NOT IN ('receive', 'reduce', 'transfer') THEN
        RAISE EXCEPTION 'Invalid stock movement.'
            USING ERRCODE = 'P1002';
    END IF;
    -- Transfers require two different warehouses.
    IF p_action = 'transfer' AND (p_destination IS NULL OR p_destination = p_warehouse) THEN
        RAISE EXCEPTION 'A different destination warehouse is required.'
            USING ERRCODE = 'P1002';
    END IF;
    -- Lock the product to prevent concurrent stock movements.
    PERFORM
        1
    FROM
        products
    WHERE
        product_id = p_product
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product does not exist.'
            USING ERRCODE = 'P1003';
    END IF;
    -- Check the source warehouse exists.
    PERFORM
        1
    FROM
        warehouses
    WHERE
        warehouse_id = p_warehouse
    FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Warehouse does not exist.'
            USING ERRCODE = 'P1002';
    END IF;
    -- Check the destination warehouse exists.
    IF p_action = 'transfer' THEN
        PERFORM
            1
        FROM
            warehouses
        WHERE
            warehouse_id = p_destination
        FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Destination warehouse does not exist.'
                USING ERRCODE = 'P1002';
        END IF;
    END IF;
    -- Reduce source stock for reductions and transfers.
    IF p_action IN ('reduce', 'transfer') THEN
        UPDATE
            inventory
        SET
            quantity = quantity - p_quantity
        WHERE
            warehouse_id = p_warehouse
            AND product_id = p_product
            AND quantity >= p_quantity;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Insufficient stock.'
                USING ERRCODE = 'P1004';
        END IF;
    END IF;
    -- Increase stock for receipts and transfers.
    IF p_action IN ('receive', 'transfer') THEN
        INSERT INTO inventory (warehouse_id, product_id, quantity)
            VALUES (
                CASE WHEN p_action = 'transfer' THEN
                    p_destination
                ELSE
                    p_warehouse
                END, p_product, p_quantity)
        ON CONFLICT (warehouse_id, product_id)
            DO UPDATE SET
                quantity = inventory.quantity + EXCLUDED.quantity;
    END IF;
END;
$$;

