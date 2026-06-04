-- ============================================
-- MASTER UPGRADE INSTALLATION SCRIPT
-- Execute this to install all upgrades
-- ============================================

USE restaurant_management;

SELECT '=== INSTALLING UPGRADES ===' AS Status;

SOURCE upgrades/01_audit_trail.sql;
SOURCE upgrades/02_security_enhancements.sql;
SOURCE upgrades/03_inventory_management.sql;
SOURCE upgrades/04_payment_system.sql;
SOURCE upgrades/05_performance_indexes.sql;

SELECT '=== ALL UPGRADES INSTALLED ===' AS Status;
