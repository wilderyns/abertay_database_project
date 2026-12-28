\echo Creating department deletion procedure
CREATE OR REPLACE PROCEDURE delete_department (p_department_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the department exists and hasn't been modified.
    PERFORM
        1
    FROM
        departments
    WHERE
        department_id = p_department_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Department has been modified or no longer exists.';
    END IF;
    -- Check for current employee assignments.
    IF EXISTS (
        SELECT
            1
        FROM
            department_assignment
        WHERE
            department_id = p_department_id
            AND end_date IS NULL) THEN
    RAISE EXCEPTION 'Department currently has employees assigned to it.';
END IF;
            -- Check for a current department manager.
            IF EXISTS (
                SELECT
                    1
                FROM
                    department_manager
                WHERE
                    department_id = p_department_id
                    AND end_date IS NULL) THEN
            RAISE EXCEPTION 'Department currently has an assigned manager.';
END IF;
            -- Check for any associated projects.
            IF EXISTS (
                SELECT
                    1
                FROM
                    projects
                WHERE
                    department_id = p_department_id) THEN
            RAISE EXCEPTION 'Department has associated projects.';
END IF;
            -- Check for associated locations.
            IF EXISTS (
                SELECT
                    1
                FROM
                    locations
                WHERE
                    department_id = p_department_id) THEN
            RAISE EXCEPTION 'Department has associated locations.';
END IF;
            -- Preserve historical employee assignments.
            IF EXISTS (
                SELECT
                    1
                FROM
                    department_assignment
                WHERE
                    department_id = p_department_id) THEN
            RAISE EXCEPTION 'Department has historical employee assignments.';
END IF;
            -- Preserve historical management records.
            IF EXISTS (
                SELECT
                    1
                FROM
                    department_manager
                WHERE
                    department_id = p_department_id) THEN
            RAISE EXCEPTION 'Department has historical management records.';
END IF;

            DELETE FROM departments
            WHERE department_id = p_department_id;
END;
$$;

