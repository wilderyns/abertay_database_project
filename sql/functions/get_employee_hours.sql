\echo Creating employee hours function
CREATE OR REPLACE FUNCTION get_employee_hours (p_employee_id UUID)
    RETURNS NUMERIC
    LANGUAGE plpgsql
    STABLE
    AS $$
DECLARE
    v_total_hours NUMERIC;
BEGIN
    -- Calculate the total weekly hours across all assigned projects.
    SELECT
        COALESCE(SUM(hours_per_week), 0)
    INTO
        v_total_hours
    FROM
        project_assignment
    WHERE
        employee_id = p_employee_id;

    RETURN v_total_hours;
END;
$$;

