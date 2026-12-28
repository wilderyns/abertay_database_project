-- HCS505 - Al Wilde
-- Creates all the tables
-- Postgres 19 required due to using uuidv7() over gen_random_uuid() for uuidv4, more performant and the latest and greatest
SET LOCAL search_path = public;

CREATE TABLE departments (
    department_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    name VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    employee_name VARCHAR(201) GENERATED ALWAYS AS (first_name || ' ' || last_name) STORED,
    national_insurance VARCHAR(20) NOT NULL UNIQUE,
    salary NUMERIC(12, 2) NOT NULL,
    dob DATE NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    phone_type VARCHAR(10) NOT NULL,
    address1 VARCHAR(255) NOT NULL,
    address2 VARCHAR(255),
    town VARCHAR(100) NOT NULL,
    county VARCHAR(100) NOT NULL,
    postcode VARCHAR(20) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    supervisor_id UUID,
    CONSTRAINT employee_phone_type_ck CHECK (phone_type IN ('landline', 'mobile')),
    CONSTRAINT employee_dob_ck CHECK (dob < start_date),
    CONSTRAINT employee_dates_ck CHECK (start_date < end_date),
    CONSTRAINT employee_supervisor_fk FOREIGN KEY (supervisor_id) REFERENCES employees (employee_id),
    CONSTRAINT employee_national_insurance_ck CHECK (national_insurance ~ '^[A-Z]{2}[0-9]{6}[A-Z]$'),
    -- An employee probably shouldn't be able to supervise themselves
    CONSTRAINT employee_self_supervisor_ck CHECK (employee_id <> supervisor_id)
);

CREATE TABLE locations (
    location_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    department_id UUID NOT NULL REFERENCES departments (department_id),
    name VARCHAR(150) NOT NULL
);

CREATE TABLE projects (
    project_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    department_id UUID NOT NULL REFERENCES departments (department_id),
    location_id UUID NOT NULL REFERENCES locations (location_id),
    name VARCHAR(150) NOT NULL
);

CREATE TABLE dependants (
    dependant_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    employee_id UUID NOT NULL REFERENCES employees (employee_id),
    first_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    relationship VARCHAR(50) NOT NULL
);

CREATE TABLE department_assignment (
    employee_id UUID NOT NULL REFERENCES employees (employee_id),
    department_id UUID NOT NULL REFERENCES departments (department_id),
    start_date DATE NOT NULL,
    end_date DATE,
    CONSTRAINT department_assignment_pk PRIMARY KEY (employee_id, start_date)
);

CREATE TABLE department_manager (
    department_id UUID NOT NULL REFERENCES departments (department_id),
    employee_id UUID NOT NULL REFERENCES employees (employee_id),
    start_date DATE NOT NULL,
    end_date DATE,
    CONSTRAINT department_manager_pk PRIMARY KEY (department_id, start_date)
);

CREATE TABLE project_assignment (
    employee_id UUID NOT NULL REFERENCES employees (employee_id),
    project_id UUID NOT NULL REFERENCES projects (project_id),
    hours_per_week NUMERIC(5, 2) NOT NULL,
    CONSTRAINT project_assignment_pk PRIMARY KEY (employee_id, project_id)
);

CREATE TABLE customers (
    customer_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    employee_id UUID NOT NULL REFERENCES employees (employee_id),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    order_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    customer_id UUID NOT NULL REFERENCES customers (customer_id),
    order_date DATE NOT NULL
);

CREATE TABLE products (
    product_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    name VARCHAR(150) NOT NULL
);

CREATE TABLE product_order (
    order_id UUID NOT NULL REFERENCES orders (order_id),
    product_id UUID NOT NULL REFERENCES products (product_id),
    quantity NUMERIC(10, 0) NOT NULL,
    CONSTRAINT product_order_pk PRIMARY KEY (order_id, product_id),
    CONSTRAINT product_order_quantity_ck CHECK (quantity > 0)
);

CREATE TABLE warehouses (
    warehouse_id UUID PRIMARY KEY DEFAULT uuidv7 (),
    name VARCHAR(150) NOT NULL
);

CREATE TABLE inventory (
    warehouse_id UUID NOT NULL REFERENCES warehouses (warehouse_id),
    product_id UUID NOT NULL REFERENCES products (product_id),
    quantity NUMERIC(10, 0) NOT NULL,
    CONSTRAINT inventory_pk PRIMARY KEY (warehouse_id, product_id),
    CONSTRAINT inventory_quantity_ck CHECK (quantity >= 0)
);

CREATE UNIQUE INDEX dept_asg_current_uq ON department_assignment (employee_id)
WHERE
    end_date IS NULL;

CREATE UNIQUE INDEX department_manager_current_uq ON department_manager (department_id)
WHERE
    end_date IS NULL;

