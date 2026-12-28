\echo Creating warehouse deletion procedure
CREATE OR REPLACE PROCEDURE delete_warehouse (p_warehouse_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the warehouse exists and hasn't been modified.
    PERFORM
        1
    FROM
        warehouses
    WHERE
        warehouse_id = p_warehouse_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Warehouse has been modified or no longer exists.';
    END IF;
    -- Check for remaining stock.
    IF EXISTS (
        SELECT
            1
        FROM
            inventory
        WHERE
            warehouse_id = p_warehouse_id
            AND quantity > 0) THEN
    RAISE EXCEPTION 'Warehouse still contains stock. Reduce or transfer stock before deleting.';
END IF;
            -- Remove empty inventory records.
            DELETE FROM inventory
            WHERE warehouse_id = p_warehouse_id
                AND quantity = 0;

            DELETE FROM warehouses
            WHERE warehouse_id = p_warehouse_id;
END;
$$;

