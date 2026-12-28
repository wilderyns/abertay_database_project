UPDATE
    warehouses
SET
    name = :name
WHERE
    warehouse_id = :warehouse_id
    AND xmin::TEXT = :version
RETURNING
    warehouse_id;

