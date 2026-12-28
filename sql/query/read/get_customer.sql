SELECT
    *,
    xmin::TEXT AS version
FROM
    customers
WHERE
    customer_id = :customer_id;

