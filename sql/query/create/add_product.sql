-- Another simple insert
INSERT INTO products (name)
    VALUES (:name)
RETURNING
    product_id;

