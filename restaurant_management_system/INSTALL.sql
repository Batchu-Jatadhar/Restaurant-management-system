-- ============================================
-- MASTER INSTALLATION SCRIPT
-- Restaurant Management System
-- Execute this file to set up the entire database
-- ============================================

-- This script will:
-- 1. Create the database
-- 2. Create all tables (entities and relationships)
-- 3. Create triggers
-- 4. Create stored procedures
-- 5. Create views
-- 6. Insert sample data

-- ============================================
-- STEP 1: Create Database
-- ============================================
SOURCE database/01_create_database.sql;

-- ============================================
-- STEP 2: Create Entity Tables
-- ============================================
SOURCE database/02_create_entity_tables.sql;

-- ============================================
-- STEP 3: Create Relationship Tables
-- ============================================
SOURCE database/03_create_relationship_tables.sql;

-- ============================================
-- STEP 4: Create Triggers
-- ============================================
SOURCE triggers/create_triggers.sql;

-- ============================================
-- STEP 5: Create Stored Procedures
-- ============================================
SOURCE procedures/01_order_procedures.sql;
SOURCE procedures/02_table_procedures.sql;
SOURCE procedures/03_customer_staff_procedures.sql;
SOURCE procedures/04_reporting_procedures.sql;

-- ============================================
-- STEP 6: Create Views
-- ============================================
SOURCE views/create_views.sql;

-- ============================================
-- STEP 7: Insert Sample Data (Optional)
-- ============================================
-- Uncomment the line below if you want sample data
-- SOURCE sample_data/insert_sample_data.sql;

-- ============================================
-- VERIFICATION
-- ============================================

USE restaurant_management;

SELECT '=== DATABASE SETUP COMPLETE ===' AS Status;
SELECT DATABASE() AS Current_Database;

-- Show all tables
SELECT 'Tables Created:' AS Info;
SHOW TABLES;

-- Show all procedures
SELECT 'Stored Procedures Created:' AS Info;
SHOW PROCEDURE STATUS WHERE Db = 'restaurant_management';

-- Show all triggers
SELECT 'Triggers Created:' AS Info;
SHOW TRIGGERS;

-- Show all views
SELECT 'Views Created:' AS Info;
SHOW FULL TABLES WHERE Table_type = 'VIEW';

SELECT '=== INSTALLATION SUCCESSFUL ===' AS Status;
SELECT 'You can now use the restaurant management system!' AS Message;
SELECT 'Run: SOURCE sample_data/insert_sample_data.sql to add test data' AS Next_Step;
