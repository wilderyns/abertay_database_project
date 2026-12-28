\echo Creating department assignment procedure
CREATE OR REPLACE PROCEDURE assign_department (p_employee_id UUID, p_department_id UUID, p_start_date DATE)
LANGUAGE plpgsql
AS $$
DECLARE
    v_employment_start DATE;
    v_current_department UUID;
    v_current_start DATE;
BEGIN
    -- Check the employee exists and is currently employed.
    SELECT
        start_date
    INTO
        v_employment_start
    FROM
        employees
    WHERE
        employee_id = p_employee_id
        AND start_date <= CURRENT_DATE
        AND (end_date IS NULL
            OR end_date >= CURRENT_DATE)
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee does not exist or is no longer employed.';
    END IF;
    -- Check the department exists.
    PERFORM
        1
    FROM
        departments
    WHERE
        department_id = p_department_id
    FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Department does not exist.';
    END IF;
    -- Can't assign someone before they joined the company.
    IF p_start_date IS NULL OR p_start_date < v_employment_start THEN
        RAISE EXCEPTION 'Assignment cannot precede employment.';
    END IF;

    IF p_start_date > CURRENT_DATE THEN
        RAISE EXCEPTION 'Assignment cannot commence in the future.';
    END IF;
    -- Retrieve the current department assignment.
    SELECT
        department_id,
        start_date
    INTO
        v_current_department,
        v_current_start
    FROM
        department_assignment
    WHERE
        employee_id = p_employee_id
        AND end_date IS NULL
    FOR UPDATE;

    IF FOUND THEN
        -- Already working in the requested department.
        IF v_current_department = p_department_id THEN
            RAISE EXCEPTION 'Employee is already assigned to this department.';
        END IF;
        -- Ensure the new assignment follows the current assignment.
        IF p_start_date <= v_current_start THEN
            RAISE EXCEPTION 'Assignment must follow the current assignment start date.';
        END IF;
    END IF;
    -- Probably best to appoint another manager before transferring them.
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
    -- Prevent the new assignment overlapping historical assignments.
    IF EXISTS (
        SELECT
            1
        FROM
            department_assignment
        WHERE
            employee_id = p_employee_id
            AND end_date >= p_start_date) THEN
    RAISE EXCEPTION 'Assignment overlaps an existing historical assignment.';
END IF;
    -- End the previous assignment, if one exists.
    UPDATE
        department_assignment
    SET
        end_date = p_start_date - 1
    WHERE
        employee_id = p_employee_id
        AND end_date IS NULL;
    -- Create the new assignment.
    INSERT INTO department_assignment (employee_id, department_id, start_date)
        VALUES (p_employee_id, p_department_id, p_start_date);
END;
$$;

