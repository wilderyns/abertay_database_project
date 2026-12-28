-- Another simple insert...
INSERT INTO warehouses (name)
    VALUES (:name)
RETURNING
    warehouse_id;

