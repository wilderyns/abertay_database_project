\echo Creating customer management procedure
CREATE OR REPLACE PROCEDURE save_customer (p_customer_id UUID, p_first_name TEXT, p_last_name TEXT, p_employee_id UUID, p_version TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Validate the customer's name.
    IF NULLIF (BTRIM(p_first_name), '') IS NULL OR NULLIF (BTRIM(p_last_name), '') IS NULL THEN
        RAISE EXCEPTION 'Customer first name and last name are required.'
            USING ERRCODE = '22023';
    END IF;
    -- Check the salesperson exists and is currently employed.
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
        RAISE EXCEPTION 'The selected salesperson is unavailable.';
    END IF;
    -- Customers must be assigned to an employee in Sales.
    PERFORM
        1
    FROM
        department_assignment da
        JOIN departments d ON da.department_id = d.department_id
    WHERE
        da.employee_id = p_employee_id
        AND da.end_date IS NULL
        AND da.start_date <= CURRENT_DATE
        AND LOWER(d.name) = 'sales' FOR SHARE OF da,
        d;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Customer must be assigned to a Sales employee.';
    END IF;
    -- A null customer ID indicates a new customer.
    IF p_customer_id IS NULL THEN
        INSERT INTO customers (first_name, last_name, employee_id)
            VALUES (BTRIM(p_first_name), BTRIM(p_last_name), p_employee_id);

    ELSE
        -- Update the customer if the record hasn't changed.
        UPDATE
            customers
        SET
            first_name = BTRIM(p_first_name),
            last_name = BTRIM(p_last_name),
            employee_id = p_employee_id
        WHERE
            customer_id = p_customer_id
            AND xmin::TEXT = p_version;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Customer has been modified or deleted.'
                USING ERRCODE = 'P1001';
        END IF;
    END IF;
END;
$$;

