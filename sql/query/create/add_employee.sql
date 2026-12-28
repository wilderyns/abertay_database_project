INSERT INTO employees (first_name, last_name, national_insurance, salary, dob, email, phone, phone_type, address1, address2, town, county, postcode, start_date, end_date, supervisor_id)
    VALUES (:first_name, :last_name, UPPER(REPLACE(:national_insurance, ' ', '')), :salary, :dob, :email, :phone, :phone_type, :address1, :address2, :town, :county, UPPER(:postcode), :start_date, :end_date, CAST(:supervisor_id AS UUID))
RETURNING
    employee_id, employee_name;

