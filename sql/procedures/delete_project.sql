\echo Creating project deletion procedure
CREATE OR REPLACE PROCEDURE delete_project (p_project_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check the project exists and hasn't been modified.
    PERFORM
        1
    FROM
        projects
    WHERE
        project_id = p_project_id
        AND xmin::TEXT = p_version
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Project has been modified or no longer exists.';
    END IF;
    -- Check for assigned employees.
    IF EXISTS (
        SELECT
            1
        FROM
            project_assignment
        WHERE
            project_id = p_project_id) THEN
    RAISE EXCEPTION 'Project currently has employees assigned to it.';
END IF;

            DELETE FROM projects
            WHERE project_id = p_project_id;
END;
$$;

