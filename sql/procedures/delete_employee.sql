\echo Creating employee deletion procedure
-- Want to get rid of an employee? In lieu of a termination column
-- let's try and remove them from the company's existence,
-- and provide a reason if we can't.
CREATE OR REPLACE PROCEDURE delete_employee (p_employee_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the employee exists - maybe someone wanted them gone too.
    PERFORM
        1
    FROM
        employees
    WHERE
        employee_id = p_employee_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee has been modified or no longer exists.';
    END IF;
    -- Are they a manager? Should probably promote someone first.
    IF EXISTS (
        SELECT
            1
        FROM
            department_manager
        WHERE
            employee_id = p_employee_id
            AND end_date IS NULL) THEN
    RAISE EXCEPTION 'Employee currently manages a department.';
END IF;
            -- Check for supervisor responsibilities.
            IF EXISTS (
                SELECT
                    1
                FROM
                    employees
                WHERE
                    supervisor_id = p_employee_id
                    AND employee_id <> p_employee_id) THEN
            RAISE EXCEPTION 'Employee is responsible for supervising other employees.';
END IF;
            -- Check they don't handle any customers.
            IF EXISTS (
                SELECT
                    1
                FROM
                    customers
                WHERE
                    employee_id = p_employee_id) THEN
            RAISE EXCEPTION 'Employee has assigned customers.';
END IF;
            -- Check for project assignments.
            IF EXISTS (
                SELECT
                    1
                FROM
                    project_assignment
                WHERE
                    employee_id = p_employee_id) THEN
            RAISE EXCEPTION 'Employee is assigned to one or more projects.';
END IF;
            -- Check for dependants.
            IF EXISTS (
                SELECT
                    1
                FROM
                    dependants
                WHERE
                    employee_id = p_employee_id) THEN
            RAISE EXCEPTION 'Employee has registered dependants.';
END IF;
            -- Preserve historical management records.
            IF EXISTS (
                SELECT
                    1
                FROM
                    department_manager
                WHERE
                    employee_id = p_employee_id) THEN
            RAISE EXCEPTION 'Employee has historical management records.';
END IF;
            -- Preserve historical department assignments.
            IF EXISTS (
                SELECT
                    1
                FROM
                    department_assignment
                WHERE
                    employee_id = p_employee_id) THEN
            RAISE EXCEPTION 'Employee has existing or historical department assignments.';
END IF;

            DELETE FROM employees
            WHERE employee_id = p_employee_id;
END;
$$;

