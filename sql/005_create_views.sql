\echo Creating project summary view
CREATE OR REPLACE VIEW vw_projects AS
SELECT
    p.project_id,
    p.name AS project_name,
    d.department_id,
    d.name AS department,
    l.location_id,
    l.name AS location,
    COUNT(pa.employee_id) AS employees,
    COALESCE(SUM(pa.hours_per_week), 0) AS weekly_hours
FROM
    projects p
    INNER JOIN departments d ON d.department_id = p.department_id
    INNER JOIN locations l ON l.location_id = p.location_id
    LEFT JOIN project_assignment pa ON pa.project_id = p.project_id
GROUP BY
    p.project_id,
    d.department_id,
    l.location_id;

\echo Creating employee view
CREATE OR REPLACE VIEW vw_employees AS
SELECT
    e.employee_id,
    e.employee_name,
    COALESCE(d.name, 'Unassigned') AS department,
    COALESCE(s.employee_name, 'Unassigned') AS supervisor,
    e.email,
    e.phone,
    e.town,
    e.start_date,
    e.end_date,
    e.last_name,
    e.first_name,
    get_employee_hours (e.employee_id) AS weekly_hours
FROM
    employees e
    LEFT JOIN department_assignment da ON da.employee_id = e.employee_id
        AND da.end_date IS NULL
    LEFT JOIN departments d ON d.department_id = da.department_id
    LEFT JOIN employees s ON s.employee_id = e.supervisor_id;

\echo Creating department view
CREATE OR REPLACE VIEW vw_departments AS
SELECT
    d.department_id,
    d.name AS department_name,
    COALESCE(e.employee_name, 'Unassigned') AS manager,
    COUNT(da.employee_id) AS employees
FROM
    departments d
    LEFT JOIN department_manager dm ON dm.department_id = d.department_id
        AND dm.end_date IS NULL
    LEFT JOIN employees e ON e.employee_id = dm.employee_id
    LEFT JOIN department_assignment da ON da.department_id = d.department_id
        AND da.end_date IS NULL
GROUP BY
    d.department_id,
    e.employee_name;

\echo Creating customer view
CREATE OR REPLACE VIEW vw_customers AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    e.employee_name AS salesperson,
    COUNT(o.order_id) AS order_count,
    MAX(o.order_date) AS last_order
FROM
    customers c
    INNER JOIN employees e ON e.employee_id = c.employee_id
    LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    e.employee_name;

\echo Creating order view
CREATE OR REPLACE VIEW vw_orders AS
SELECT
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer,
    e.employee_name AS salesperson,
    COUNT(po.product_id) AS products,
    COALESCE(SUM(po.quantity), 0) AS units
FROM
    orders o
    INNER JOIN customers c ON c.customer_id = o.customer_id
    INNER JOIN employees e ON e.employee_id = c.employee_id
    LEFT JOIN product_order po ON po.order_id = o.order_id
GROUP BY
    o.order_id,
    c.customer_id,
    e.employee_name;

\echo Creating product view
CREATE OR REPLACE VIEW vw_products AS
SELECT
    p.product_id,
    p.name AS product_name,
    COUNT(i.warehouse_id) FILTER (WHERE i.quantity > 0) AS warehouses_in_stock,
    COALESCE(SUM(i.quantity), 0) AS total_stock
FROM
    products p
    LEFT JOIN inventory i ON i.product_id = p.product_id
GROUP BY
    p.product_id;

\echo Creating warehouse view
CREATE OR REPLACE VIEW vw_warehouses AS
SELECT
    w.warehouse_id,
    w.name AS warehouse_name,
    COUNT(i.product_id) FILTER (WHERE i.quantity > 0) AS products_in_stock,
    COALESCE(SUM(i.quantity), 0) AS total_units
FROM
    warehouses w
    LEFT JOIN inventory i ON i.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id;

\echo Creating inventory view
CREATE OR REPLACE VIEW vw_inventory AS
SELECT
    p.name AS product,
    w.name AS warehouse,
    i.quantity
FROM
    inventory i
    INNER JOIN products p ON p.product_id = i.product_id
    INNER JOIN warehouses w ON w.warehouse_id = i.warehouse_id;

