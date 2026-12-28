SELECT
    *,
    xmin::TEXT AS version
FROM
    warehouses
WHERE
    warehouse_id = :warehouse_id;

