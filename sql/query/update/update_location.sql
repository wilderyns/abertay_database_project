UPDATE
    locations
SET
    name = :name
WHERE
    location_id = :location_id
    AND department_id = :department_id
RETURNING
    location_id;

