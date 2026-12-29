\echo Running database tests - departments
-- Allow us to undo the test data without ending the transaction.
SAVEPOINT department_tests;

DO $$
DECLARE
    v_homer UUID := gen_random_uuid ();
    v_burns UUID := gen_random_uuid ();
    v_school UUID;
    v_plant UUID;
    v_version TEXT;
    v_constraint TEXT;
BEGIN
    -- Create our test departments.
    INSERT INTO departments (name)
        VALUES ('Springfield Elementary School')
    RETURNING
        department_id
    INTO
        v_school;

    INSERT INTO departments (name)
        VALUES ('Springfield Nuclear Power Plant')
    RETURNING
        department_id, xmin::TEXT
    INTO
        v_plant, v_version;
    -- Create our test employees.
    INSERT INTO employees (employee_id, first_name, last_name, national_insurance, salary, dob, email, phone, phone_type, address1, town, county, postcode, start_date)
        VALUES (v_homer, 'Homer', 'Simpson', 'AB123456C', 35000, '1987-04-19', 'homer@example.com', '07700900123', 'mobile', '1 Test Road', 'Springfield', 'Hampshire', 'PO1 1AA', '2020-01-01'), (v_burns, 'Montgomery', 'Burns', 'AB123457C', 95000, '1940-01-01', 'burns@example.com', '07700900124', 'mobile', '2 Test Road', 'Springfield', 'Hampshire', 'PO1 1AB', '2020-01-01');
    -- Test 1: Assign Homer to Springfield Elementary.
    CALL assign_department (v_homer, v_school, '2020-01-01');

    IF NOT EXISTS (
        SELECT
            1
        FROM
            department_assignment
        WHERE
            employee_id = v_homer
            AND department_id = v_school
            AND start_date = '2020-01-01'
            AND end_date IS NULL) THEN
    RAISE EXCEPTION 'FAIL - Initial department assignment';
END IF;

    RAISE NOTICE 'PASS - Employee assigned to department';
    -- Test 2: Attempt to bypass the procedure and assign Homer to two departments simultaneously.
    BEGIN
        INSERT INTO department_assignment (employee_id, department_id, start_date)
            VALUES (v_homer, v_plant, '2020-02-01');

        RAISE EXCEPTION 'FAIL - Multiple current assignments accepted';

    EXCEPTION
        WHEN unique_violation THEN
            GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;

            IF v_constraint <> 'dept_asg_current_uq' THEN
                RAISE;
                END IF;

                RAISE NOTICE 'PASS - Multiple current assignments rejected';
    END;
    -- Test 3: Transfer Homer to the nuclear power plant.
    CALL assign_department (v_homer, v_plant, '2021-01-01');

    IF NOT EXISTS (
        SELECT
            1
        FROM
            department_assignment
        WHERE
            employee_id = v_homer
            AND department_id = v_school
            AND start_date = '2020-01-01'
            AND end_date = '2020-12-31')
    OR NOT EXISTS (
        SELECT
            1
        FROM
            department_assignment
        WHERE
            employee_id = v_homer
            AND department_id = v_plant
            AND start_date = '2021-01-01'
            AND end_date IS NULL) THEN
    RAISE EXCEPTION 'FAIL - Department assignment history incorrect';
END IF;

RAISE NOTICE 'PASS - Employee transferred and history preserved';
-- Test 4: Mr Burns probably shouldn't be teaching.
CALL assign_department (v_burns, v_plant, '2020-01-01');
CALL assign_department_manager (v_plant, v_burns, '2020-02-01');

BEGIN
    CALL assign_department (v_burns, v_school, '2021-06-01');

    RAISE EXCEPTION 'FAIL - Current manager transferred' USING ERRCODE = 'P9001';

EXCEPTION
    WHEN raise_exception THEN
        IF SQLERRM <> 'Employee currently manages a department.' THEN
            RAISE;
            END IF;

            RAISE NOTICE 'PASS - Current manager transfer rejected';
END;
-- Test 5: Promote Homer to manager so he can take longer naps.
CALL assign_department_manager (v_plant, v_homer, '2022-01-01');

IF NOT EXISTS (
    SELECT
        1
    FROM
        department_manager
    WHERE
        department_id = v_plant
        AND employee_id = v_burns
        AND start_date = '2020-02-01'
        AND end_date = '2021-12-31')
    OR NOT EXISTS (
        SELECT
            1
        FROM
            department_manager
        WHERE
            department_id = v_plant
            AND employee_id = v_homer
            AND start_date = '2022-01-01'
            AND end_date IS NULL) THEN
    RAISE EXCEPTION 'FAIL - Management history incorrect';
END IF;

RAISE NOTICE 'PASS - Manager replaced and history preserved';
-- Test 6: Attempt to delete a populated department.
BEGIN
    CALL delete_department (v_plant, v_version);

    RAISE EXCEPTION 'FAIL - Populated department deleted' USING ERRCODE = 'P9001';

EXCEPTION
    WHEN raise_exception THEN
        IF SQLERRM <> 'Department currently has employees assigned to it.' THEN
            RAISE;
            END IF;

            RAISE NOTICE 'PASS - Populated department deletion rejected';
END;

END;

$$;

-- Remove all test data.
ROLLBACK TO SAVEPOINT department_tests;

RELEASE SAVEPOINT department_tests;

\echo All department tests completed successfully
