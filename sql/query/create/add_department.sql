-- Simple insert into departments
INSERT INTO departments (name)
    VALUES (:name)
RETURNING
    department_id, name;

