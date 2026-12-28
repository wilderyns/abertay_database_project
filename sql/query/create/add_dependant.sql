-- Simple insert into dependants
INSERT INTO dependants (employee_id, first_name, dob, relationship)
    VALUES (:employee_id, :first_name, :dob, :relationship)
RETURNING
    dependant_id;

