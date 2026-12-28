-- Simple insert into locations
INSERT INTO locations (department_id, name)
    VALUES (:department_id, :name)
RETURNING
    location_id;

