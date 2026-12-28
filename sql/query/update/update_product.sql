UPDATE
    products
SET
    name = :name
WHERE
    product_id = :product_id
    AND xmin::TEXT = :version
RETURNING
    product_id;

