\echo Creating department manager assignment procedure
CREATE OR REPLACE PROCEDURE assign_department_manager (p_department_id UUID, p_employee_id UUID, p_start_date DATE)
LANGUAGE plpgsql
AS $$
DECLARE
    v_assignment_start DATE;
    v_current_manager UUID;
    v_current_start DATE;
BEGIN
    -- Check the employee exists and is currently employed.
    PERFORM
        1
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
    -- Lock the department to prevent concurrent management appointments.
    PERFORM
        1
    FROM
        departments
    WHERE
        department_id = p_department_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Department does not exist.';
    END IF;
    -- Validate the appointment date.
    IF p_start_date IS NULL OR p_start_date > CURRENT_DATE THEN
        RAISE EXCEPTION 'Invalid management appointment date.';
    END IF;
    -- Check they actually work in the department.
    SELECT
        start_date
    INTO
        v_assignment_start
    FROM
        department_assignment
    WHERE
        employee_id = p_employee_id
        AND department_id = p_department_id
        AND end_date IS NULL
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Employee is not assigned to this department.';
    END IF;
    -- They can't manage a department before joining it.
    IF p_start_date < v_assignment_start THEN
        RAISE EXCEPTION 'Appointment cannot precede department assignment.';
    END IF;
    -- Retrieve the current manager.
    SELECT
        employee_id,
        start_date
    INTO
        v_current_manager,
        v_current_start
    FROM
        department_manager
    WHERE
        department_id = p_department_id
        AND end_date IS NULL
    FOR UPDATE;

    IF FOUND THEN
        IF v_current_manager = p_employee_id THEN
            RAISE EXCEPTION 'Employee already manages this department.';
        END IF;

        IF p_start_date <= v_current_start THEN
            RAISE EXCEPTION 'Appointment must follow the current manager start date.';
        END IF;
    END IF;
    -- Check for overlapping historical appointments.
    IF EXISTS (
        SELECT
            1
        FROM
            department_manager
        WHERE
            department_id = p_department_id
            AND end_date >= p_start_date) THEN
    RAISE EXCEPTION 'Appointment overlaps an existing historical appointment.';
END IF;
    -- End the previous management appointment.
    UPDATE
        department_manager
    SET
        end_date = p_start_date - 1
    WHERE
        department_id = p_department_id
        AND end_date IS NULL;
    -- Appoint the new manager.
    INSERT INTO department_manager (department_id, employee_id, start_date)
        VALUES (p_department_id, p_employee_id, p_start_date);
END;
$$;

