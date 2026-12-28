-- Calls our create order procedure using CAST to get the id, date, and JSON as the correct types
SELECT
    create_order (CAST(:customer_id AS UUID), CAST(:order_date AS DATE), CAST(:items AS JSONB)) AS order_id;

