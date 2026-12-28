SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer,
    e.employee_id,
    e.employee_name AS salesperson,
    o.xmin::TEXT AS version
FROM
    orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    INNER JOIN employees e ON c.employee_id = e.employee_id
WHERE
    o.order_id = :order_id;

