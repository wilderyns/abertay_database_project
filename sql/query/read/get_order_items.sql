SELECT
    p.product_id,
    p.name AS product,
    po.quantity
FROM
    product_order po
    INNER JOIN products p ON po.product_id = p.product_id
WHERE
    po.order_id = :order_id
ORDER BY
    p.name;

