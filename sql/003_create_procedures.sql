\set ON_ERROR_STOP on
\echo Creating procedures
-- Assignments
\ir procedures/assign_department.sql
\ir procedures/assign_department_manager.sql
\ir procedures/assign_project.sql
-- Customers
\ir procedures/save_customer.sql
-- Orders
\ir procedures/create_order.sql
-- Inventory
\ir procedures/move_stock.sql
-- Deletions
\ir procedures/delete_employee.sql
\ir procedures/delete_department.sql
\ir procedures/delete_project.sql
\ir procedures/delete_customer.sql
\ir procedures/delete_product.sql
\ir procedures/delete_warehouse.sql
\ir procedures/delete_order.sql
\echo Procedures created successfully
