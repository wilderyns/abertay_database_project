-- HCS505 - Al Wilde
-- Get CSV data in staging tables, validate, and move into the production tables
\echo Creating departments and employee staging tables
CREATE TEMP TABLE stg_departments (
    name TEXT
) ON COMMIT DROP;

CREATE TEMP TABLE stg_employees (
    first_name TEXT,
    last_name TEXT,
    national_insurance TEXT,
    salary TEXT,
    dob TEXT,
    email TEXT,
    phone TEXT,
    phone_type TEXT,
    address1 TEXT,
    address2 TEXT,
    town TEXT,
    county TEXT,
    postcode TEXT,
    start_date TEXT,
    end_date TEXT
) ON COMMIT DROP;

\echo Loading departments and employees from CSV
-- Execution of this script happens from inside ./sql when run so we need to traverse back to seeds.
\copy stg_departments FROM '../seeds/departments.csv' WITH (FORMAT CSV, HEADER MATCH)
\copy stg_employees FROM '../seeds/employees.csv' WITH (FORMAT CSV, HEADER MATCH)
\echo Cleaning imported data
UPDATE
    stg_departments
SET
    name = NULLIF (TRIM(name), '');

UPDATE
    stg_employees
SET
    first_name = NULLIF (TRIM(first_name), ''),
    last_name = NULLIF (TRIM(last_name), ''),
    national_insurance = NULLIF (UPPER(REPLACE(national_insurance, ' ', '')), ''), salary = TRIM(salary), dob = TRIM(dob), email = NULLIF (LOWER(TRIM(email)), ''), phone = NULLIF (REPLACE(TRIM(phone), ' ', ''), ''), phone_type = LOWER(TRIM(phone_type)), address1 = NULLIF (TRIM(address1), ''), address2 = NULLIF (TRIM(address2), ''), town = NULLIF (TRIM(town), ''), county = NULLIF (TRIM(county), ''), postcode = NULLIF (UPPER(TRIM(postcode)), ''), start_date = TRIM(start_date), end_date = NULLIF (TRIM(end_date), '');

\echo running national insurance number validation
DO $$
BEGIN
    -- Check for duplicate NI numbers
    IF EXISTS (
        SELECT
            national_insurance
        FROM
            stg_employees
        GROUP BY
            national_insurance
        HAVING
            COUNT(*) > 1) THEN
    RAISE EXCEPTION 'Duplicate NI number in employees.csv.';
END IF;
    -- Check NI number is in a valid format (2 letters, 6 digits, and a letter)
    IF EXISTS (
        SELECT
        FROM
            stg_employees
        WHERE
            national_insurance IS NULL
            OR national_insurance !~ '^[A-Z]{2}[0-9]{6}[A-Z]$') THEN
    RAISE EXCEPTION 'Invalid NI number format.';
END IF;
    -- Check employee is born before they started, and they started before they left
    IF EXISTS (
        SELECT
        FROM
            stg_employees
        WHERE
            dob::DATE >= start_date::DATE
            OR end_date::DATE < start_date::DATE) THEN
    RAISE EXCEPTION 'Check dates of birth and employment dates.';
END IF;
END;
$$;

\echo Inserting departments
INSERT INTO public.departments (name)
SELECT
    name
FROM
    stg_departments;

\echo Inserting employees
INSERT INTO public.employees (first_name, last_name, national_insurance, salary, dob, email, phone, phone_type, address1, address2, town, county, postcode, start_date, end_date)
SELECT
    first_name,
    last_name,
    national_insurance,
    salary::NUMERIC,
    dob::DATE,
    email,
    phone,
    phone_type,
    address1,
    address2,
    town,
    county,
    postcode,
    start_date::DATE,
    end_date::DATE
FROM
    stg_employees;

\echo Finished importing employees and departments. Summary:
SELECT
    'Departments' AS dataset,
    COUNT(*) AS rows_loaded
FROM
    public.departments
UNION ALL
SELECT
    'Employees',
    COUNT(*)
FROM
    public.employees;

