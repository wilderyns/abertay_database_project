\echo Populating inventory
WITH stock AS (
    -- For fun let's have 5 products without any inventory.
    -- Can be used to demonstrate adding stock to products that are out of stock.
    SELECT
        product_id
    FROM
        products
    ORDER BY
        RANDOM()
    LIMIT 95)
INSERT INTO inventory (warehouse_id, product_id, quantity)
SELECT
    w.warehouse_id,
    s.product_id,
    CASE WHEN RANDOM() < 0.05 THEN
        0
    ELSE
        1 + FLOOR(RANDOM() * 500)::INT
    END
FROM
    warehouses w
    CROSS JOIN stock s
ORDER BY
    RANDOM()
LIMIT 350;

