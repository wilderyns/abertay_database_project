\echo Running database tests - employee
-- If this script were executed independently, or did not clean up after itself, a BEGIN / ROLLBACK or SAVEPOINT could be used to prevent permanent changes to the database.
-- However, the PHP ScriptService executes each script within a single transaction, committing on success and rolling back on failure. As these tests remove their own test data, no additional transaction management is required.
DO $$
DECLARE
    v_employee_id UUID;
    v_employee_name TEXT;
    v_version TEXT;
BEGIN
    -- Test 1: Create an employee.
    INSERT INTO employees (first_name, last_name, national_insurance, salary, dob, email, phone, phone_type, address1, town, county, postcode, start_date)
        VALUES ('Homer', 'Simpson', 'AB123456C', 35000, '1987-04-19', 'homer.simpson@wilde.io', '07700900123', 'mobile', '1 Test Road', 'Test Town', 'Test County', 'PO1 1AA', '2020-01-01')
    RETURNING
        employee_id, employee_name, xmin::TEXT
    INTO
        v_employee_id, v_employee_name, v_version;

    IF v_employee_name IS DISTINCT FROM 'Homer Simpson' THEN
        RAISE EXCEPTION 'FAIL - Incorrect generated employee name';
    END IF;

    RAISE NOTICE 'PASS - Employee created';
    -- Test 2: Reject an invalid phone type.
    BEGIN
        UPDATE
            employees
        SET
            phone_type = 'invalid'
        WHERE
            employee_id = v_employee_id;

        RAISE EXCEPTION 'FAIL - Invalid phone type accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS - Invalid phone type rejected';
    END;
    -- Test 3: Reject deletion of an employee with dependants.
    INSERT INTO dependants (employee_id, first_name, dob, relationship)
        VALUES (v_employee_id, 'Marge', '1987-04-19', 'Wife');

        BEGIN
            CALL delete_employee (v_employee_id, v_version);

            RAISE EXCEPTION 'FAIL - Employee with dependants deleted' USING ERRCODE = 'P9001';

        EXCEPTION
            WHEN raise_exception THEN
                IF SQLERRM <> 'Employee has registered dependants.' THEN
                    RAISE;
                    END IF;

                    RAISE NOTICE 'PASS - Dependant prevented employee deletion';
        END;
        -- Test 4: Delete an employee without associated records.
        DELETE FROM dependants
        WHERE employee_id = v_employee_id;

            CALL delete_employee (v_employee_id, v_version);

            IF EXISTS (
                SELECT
                    1
                FROM
                    employees
                WHERE
                    employee_id = v_employee_id) THEN
            RAISE EXCEPTION 'FAIL - Employee was not deleted :(';
END IF;

RAISE NOTICE 'PASS - Employee deleted successfully';

END;

$$;

\echo All employee tests completed successfully
