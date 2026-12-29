\echo Running database tests - projects
SAVEPOINT project_tests;

DO $$
DECLARE
    v_homer UUID;
    v_plant UUID;
    v_school UUID;
    v_site UUID;
    v_safety UUID;
    v_reactor UUID;
    v_version TEXT;
    v_hours NUMERIC;
BEGIN
    -- Create test departments.
    INSERT INTO departments (name)
        VALUES ('Springfield Nuclear Power Plant')
    RETURNING
        department_id
    INTO
        v_plant;

    INSERT INTO departments (name)
        VALUES ('Springfield Elementary School')
    RETURNING
        department_id
    INTO
        v_school;
    -- Create a test location.
    INSERT INTO locations (department_id, name)
        VALUES (v_plant, 'Sector 7G')
    RETURNING
        location_id
    INTO
        v_site;
    -- Create Homer.
    INSERT INTO employees (first_name, last_name, national_insurance, salary, dob, email, phone, phone_type, address1, town, county, postcode, start_date)
        VALUES ('Homer', 'Simpson', 'AB123456C', 35000, '1987-04-19', 'homer@example.com', '07700900123', 'mobile', '742 Evergreen Terrace', 'Springfield', 'Hampshire', 'PO1 1AA', '2020-01-01')
    RETURNING
        employee_id
    INTO
        v_homer;
    -- Assign Homer to the power plant.
    INSERT INTO department_assignment (employee_id, department_id, start_date)
        VALUES (v_homer, v_plant, '2020-01-01');
    -- Create two projects controlled by different departments.
    INSERT INTO projects (name, department_id, location_id)
        VALUES ('School safety visit', v_school, v_site)
    RETURNING
        project_id, xmin::TEXT
    INTO
        v_safety, v_version;

    INSERT INTO projects (name, department_id, location_id)
        VALUES ('Reactor inspection', v_plant, v_site)
    RETURNING
        project_id
    INTO
        v_reactor;
    -- Test 1: Employees without projects should have zero hours.
    IF get_employee_hours (v_homer) IS DISTINCT FROM 0 THEN
        RAISE EXCEPTION 'FAIL - Expected zero working hours';
    END IF;

    RAISE NOTICE 'PASS - Unassigned employee has zero hours';
    -- Test 2: Assign Homer to another department's project.
    CALL assign_project (v_safety, v_homer, 10);

    IF NOT EXISTS (
        SELECT
            1
        FROM
            project_assignment
        WHERE
            project_id = v_safety
            AND employee_id = v_homer
            AND hours_per_week = 10) THEN
    RAISE EXCEPTION 'FAIL - Cross-department project assignment';
END IF;

    RAISE NOTICE 'PASS - Cross-department project assignment';
    -- Test 3: Update an existing project assignment.
    CALL assign_project (v_safety, v_homer, 12.5);

    IF (
        SELECT
            hours_per_week
        FROM
            project_assignment
        WHERE
            project_id = v_safety AND employee_id = v_homer) IS DISTINCT FROM 12.5 THEN
        RAISE EXCEPTION 'FAIL - Project hours not updated';
    END IF;

    RAISE NOTICE 'PASS - Existing project assignment updated';
    -- Test 4: Reject invalid weekly hours.
    FOREACH v_hours IN ARRAY ARRAY[NULL, 0, -1, 168.01, 1.234] LOOP
        BEGIN
            CALL assign_project (v_safety, v_homer, v_hours);

            RAISE EXCEPTION 'FAIL - Accepted % hours', v_hours;

        EXCEPTION
            WHEN SQLSTATE '22023' THEN
                IF SQLERRM <> 'Invalid weekly hours.' THEN
                    RAISE;
                    END IF;
        END;
END LOOP;

RAISE NOTICE 'PASS - Invalid weekly hours rejected';
-- Test 5: Calculate total hours across multiple projects.
CALL assign_project (v_reactor, v_homer, 25);

IF get_employee_hours (v_homer) IS DISTINCT FROM 37.5 THEN
    RAISE EXCEPTION 'FAIL - Incorrect total project hours';
    END IF;

    RAISE NOTICE 'PASS - Total project hours calculated correctly';
    -- Test 6: Prevent deletion of a project with employees.
    BEGIN
        CALL delete_project (v_safety, v_version);

        RAISE EXCEPTION 'FAIL - Project with employees deleted' USING ERRCODE = 'P9001';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Project currently has employees assigned to it.' THEN
                RAISE;
                END IF;

                RAISE NOTICE 'PASS - Project deletion prevented';
    END;
    -- Test 7: Remove Homer and delete the empty project.
    DELETE FROM project_assignment
    WHERE project_id = v_safety
        AND employee_id = v_homer;

        CALL delete_project (v_safety, v_version);

        IF EXISTS (
            SELECT
                1
            FROM
                projects
            WHERE
                project_id = v_safety)
        OR get_employee_hours (v_homer) IS DISTINCT FROM 25 THEN
        RAISE EXCEPTION 'FAIL - Project deletion or remaining hours incorrect';
END IF;

RAISE NOTICE 'PASS - Empty project deleted successfully';

END;

$$;

ROLLBACK TO SAVEPOINT project_tests;

RELEASE SAVEPOINT project_tests;

\echo All project tests completed successfully
