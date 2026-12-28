-- Another simple insert
INSERT INTO projects (name, department_id, location_id)
    VALUES (:name, :department_id, :location_id)
RETURNING
    project_id;

