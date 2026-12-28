\echo Creating project assignment procedure
CREATE OR REPLACE PROCEDURE assign_project (p_project_id UUID, p_employee_id UUID, p_hours NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    -- There are only 168 hours in a week.
    IF p_hours IS NULL OR p_hours < 0.01 OR p_hours > 168 OR p_hours <> ROUND(p_hours, 2) THEN
        RAISE EXCEPTION 'Invalid weekly hours.'
            USING ERRCODE = '22023';
    END IF;
    -- Check the employee is currently employed.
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
    -- Check the project exists.
    PERFORM
        1
    FROM
        projects
    WHERE
        project_id = p_project_id
    FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Project does not exist.';
    END IF;
    -- Assign the employee or update their existing allocation.
    INSERT INTO project_assignment (employee_id, project_id, hours_per_week)
        VALUES (p_employee_id, p_project_id, p_hours)
    ON CONFLICT (employee_id, project_id)
        DO UPDATE SET
            hours_per_week = EXCLUDED.hours_per_week;
END;
$$;

