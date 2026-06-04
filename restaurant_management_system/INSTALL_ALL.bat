@echo off
echo ============================================
echo Restaurant Management System - Full Setup
echo ============================================
echo.

set /p MYSQL_USER="Enter MySQL username (default: root): "
if "%MYSQL_USER%"=="" set MYSQL_USER=root

echo.
echo Installing base system...
mysql -u %MYSQL_USER% -p < INSTALL_VSCODE.sql

echo.
echo Installing triggers...
mysql -u %MYSQL_USER% -p restaurant_management < triggers\create_triggers.sql

echo.
echo Installing procedures...
mysql -u %MYSQL_USER% -p restaurant_management < procedures\01_order_procedures.sql
mysql -u %MYSQL_USER% -p restaurant_management < procedures\02_table_procedures.sql
mysql -u %MYSQL_USER% -p restaurant_management < procedures\03_customer_staff_procedures.sql
mysql -u %MYSQL_USER% -p restaurant_management < procedures\04_reporting_procedures.sql

echo.
echo Installing views...
mysql -u %MYSQL_USER% -p restaurant_management < views\create_views.sql

echo.
echo Installing upgrades...
mysql -u %MYSQL_USER% -p restaurant_management < upgrades\01_audit_trail.sql
mysql -u %MYSQL_USER% -p restaurant_management < upgrades\02_security_enhancements.sql
mysql -u %MYSQL_USER% -p restaurant_management < upgrades\03_inventory_management.sql
mysql -u %MYSQL_USER% -p restaurant_management < upgrades\04_payment_system.sql
mysql -u %MYSQL_USER% -p restaurant_management < upgrades\05_performance_indexes.sql

echo.
echo Installing sample data...
mysql -u %MYSQL_USER% -p restaurant_management < sample_data\insert_sample_data.sql

echo.
echo ============================================
echo Installation Complete!
echo ============================================
echo.
echo To verify, run:
echo mysql -u %MYSQL_USER% -p restaurant_management -e "SHOW TABLES;"
echo.
pause
