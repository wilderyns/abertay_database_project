\set ON_ERROR_STOP on
\echo Populating demo data
SET LOCAL search_path = public;

SELECT
    SETSEED(0.728);

-- Check the database is empty before running this to prevent repopulation.
DO $$
BEGIN
    IF (
        SELECT
            COUNT(*)
        FROM
            departments) <> 5 OR NOT EXISTS (
    SELECT
    FROM
        employees) OR EXISTS (
SELECT
FROM
    department_assignment) OR EXISTS (
SELECT
FROM
    department_manager) OR EXISTS (
SELECT
FROM
    dependants) OR EXISTS (
SELECT
FROM
    locations) OR EXISTS (
SELECT
FROM
    projects) OR EXISTS (
SELECT
FROM
    project_assignment) OR EXISTS (
SELECT
FROM
    customers) OR EXISTS (
SELECT
FROM
    products) OR EXISTS (
SELECT
FROM
    inventory) OR EXISTS (
SELECT
FROM
    warehouses) OR EXISTS (
SELECT
FROM
    orders) OR EXISTS (
SELECT
FROM
    product_order) OR EXISTS (
SELECT
FROM
    employees
WHERE
    supervisor_id IS NOT NULL) THEN
        RAISE EXCEPTION 'Demo data only works on a freshly seeded database. Drop everything and try again.';
    END IF;
END;
$$;

-- Organisation
\ir demo/department_assignments.sql
\ir demo/department_managers.sql
\ir demo/employee_supervisors.sql
\ir demo/employee_dependants.sql
\ir demo/locations.sql
\ir demo/projects.sql
\ir demo/project_assignments.sql
\ir demo/customers.sql
\ir demo/products.sql
\ir demo/warehouses.sql
\ir demo/inventory.sql
\ir demo/orders.sql
\echo Demo data populated successfully
