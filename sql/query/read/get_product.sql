SELECT
    *,
    xmin::TEXT AS version
FROM
    products
WHERE
    product_id = :product_id;

