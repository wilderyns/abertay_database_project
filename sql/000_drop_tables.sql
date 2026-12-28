-- Drop all tables and views, using restrict so that we don't drop anything that depends on anything I forgot to drop
SET LOCAL search_path = public;

\echo Dropping database views
DROP VIEW IF EXISTS vw_inventory, vw_warehouses, vw_products, vw_orders, vw_customers, vw_projects, vw_departments, vw_employees RESTRICT;

\echo Dropping database procedures
DROP PROCEDURE IF EXISTS assign_department, assign_department_manager, assign_project, save_customer, move_stock, create_order, delete_employee, delete_department, delete_project, delete_customer, delete_product, delete_warehouse, delete_order RESTRICT;

\echo Dropping database tables
DROP TABLE IF EXISTS inventory, warehouses, product_order, products, orders, customers, project_assignment, department_manager, department_assignment, dependants, projects, locations, employees, departments RESTRICT;

DROP FUNCTION IF EXISTS get_employee_hours (UUID);

\echo Database objects dropped successfully
