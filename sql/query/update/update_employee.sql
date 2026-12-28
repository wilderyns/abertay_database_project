UPDATE
    employees
SET
    first_name = :first_name,
    last_name = :last_name,
    national_insurance = UPPER(REPLACE(:national_insurance, ' ', '')),
    salary = :salary,
    dob = :dob,
    email = :email,
    phone = :phone,
    phone_type = :phone_type,
    address1 = :address1,
    address2 = :address2,
    town = :town,
    county = :county,
    postcode = UPPER(:postcode),
    start_date = :start_date,
    end_date = :end_date,
    supervisor_id = CAST(:supervisor_id AS UUID)
WHERE
    employee_id = :employee_id
    AND xmin::TEXT = :version
RETURNING
    employee_id,
    employee_name;

