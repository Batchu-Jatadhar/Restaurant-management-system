-- ============================================
-- MASTER INSTALLATION SCRIPT (VS CODE COMPATIBLE)
-- Restaurant Management System
-- Execute this file to set up the entire database
-- ============================================

-- NOTE: This script combines all files for easy execution in VS Code
-- If you prefer modular installation, use the original INSTALL.sql

-- ============================================
-- STEP 1: Create Database
-- ============================================
DROP DATABASE IF EXISTS restaurant_management;
CREATE DATABASE restaurant_management;
USE restaurant_management;

SELECT '=== STEP 1: Database Created ===' AS Status;

-- ============================================
-- STEP 2: Create Entity Tables
-- ============================================

-- Customer Table
CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_customer_email (Email),
    INDEX idx_customer_phone (Phone)
);

-- Dining Tables
CREATE TABLE Dining_Tables (
    Table_Number INT PRIMARY KEY,
    Total_People INT NOT NULL,
    Time DATETIME,
    Customer_ID INT,
    Order_ID INT,
    Item_ID INT,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE SET NULL,
    INDEX idx_dining_customer (Customer_ID)
);

-- Items Table (Menu Items)
CREATE TABLE Items (
    Item_ID INT PRIMARY KEY AUTO_INCREMENT,
    Item_Name VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Price DECIMAL(10, 2) NOT NULL CHECK (Price > 0),
    Available BOOLEAN DEFAULT TRUE,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_items_category (Category),
    INDEX idx_items_available (Available)
);

-- Staff Table
CREATE TABLE Staff (
    Staff_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Rating DECIMAL(3, 2) DEFAULT 0.00 CHECK (Rating >= 0 AND Rating <= 5),
    Hire_Date DATE DEFAULT (CURRENT_DATE),
    Active BOOLEAN DEFAULT TRUE,
    INDEX idx_staff_rating (Rating),
    INDEX idx_staff_phone (Phone)
);

-- Orders Table
CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY AUTO_INCREMENT,
    Amount DECIMAL(10, 2) NOT NULL CHECK (Amount >= 0),
    Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Customer_ID INT NOT NULL,
    Staff_ID INT,
    Order_Type ENUM('Dine-in', 'Parcel') NOT NULL,
    Status ENUM('Pending', 'Preparing', 'Ready', 'Served', 'Completed') DEFAULT 'Pending',
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    INDEX idx_orders_customer (Customer_ID),
    INDEX idx_orders_staff (Staff_ID),
    INDEX idx_orders_time (Time),
    INDEX idx_orders_status (Status),
    INDEX idx_orders_type (Order_Type)
);

-- Parcel Table (Takeout Orders)
CREATE TABLE Parcel (
    Order_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Item_ID INT,
    Amount DECIMAL(10, 2) NOT NULL,
    Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Staff_ID INT,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE SET NULL,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    INDEX idx_parcel_customer (Customer_ID),
    INDEX idx_parcel_staff (Staff_ID)
);

-- Feedback Table
CREATE TABLE Feedback (
    Feedback_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Staff_ID INT,
    Order_ID INT,
    Item_ID INT,
    Staff_Rating DECIMAL(3, 2) CHECK (Staff_Rating >= 0 AND Staff_Rating <= 5),
    Item_Rating DECIMAL(3, 2) CHECK (Item_Rating >= 0 AND Item_Rating <= 5),
    Order_Count INT DEFAULT 1,
    Comments TEXT,
    Feedback_Date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE SET NULL,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE SET NULL,
    INDEX idx_feedback_customer (Customer_ID),
    INDEX idx_feedback_staff (Staff_ID),
    INDEX idx_feedback_order (Order_ID),
    INDEX idx_feedback_item (Item_ID)
);

-- Admin Table
CREATE TABLE Admin (
    Admin_ID INT PRIMARY KEY AUTO_INCREMENT,
    Phone VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Active BOOLEAN DEFAULT TRUE,
    INDEX idx_admin_email (Email),
    INDEX idx_admin_role (Role)
);

SELECT '=== STEP 2: Entity Tables Created ===' AS Status;

-- ============================================
-- STEP 3: Create Relationship Tables
-- ============================================

-- Order_Items: Orders "Has" Items
CREATE TABLE Order_Items (
    Order_ID INT,
    Item_ID INT,
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    PRIMARY KEY (Order_ID, Item_ID),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    INDEX idx_order_items_item (Item_ID)
);

-- Books_For: Customer books Dining Table
CREATE TABLE Books_For (
    Customer_ID INT,
    Table_Number INT,
    Booking_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Number_Of_People INT,
    PRIMARY KEY (Customer_ID, Table_Number, Booking_Time),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    INDEX idx_books_table (Table_Number),
    INDEX idx_books_time (Booking_Time)
);

-- Attends_To: Customer attends Dining Table
CREATE TABLE Attends_To (
    Customer_ID INT,
    Table_Number INT,
    Attendance_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Customer_ID, Table_Number, Attendance_Time),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    INDEX idx_attends_table (Table_Number),
    INDEX idx_attends_time (Attendance_Time)
);

-- Table_Has_Order: Dining Table has Orders
CREATE TABLE Table_Has_Order (
    Table_Number INT,
    Order_ID INT,
    PRIMARY KEY (Table_Number, Order_ID),
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    INDEX idx_table_order (Order_ID)
);

-- Staff_Interacts_Order: Staff serves/interacts with Orders
CREATE TABLE Staff_Interacts_Order (
    Staff_ID INT,
    Order_ID INT,
    Interaction_Type ENUM('Serves', 'Prepares', 'Delivers') DEFAULT 'Serves',
    Interaction_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Staff_ID, Order_ID),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    INDEX idx_staff_interact_order (Order_ID),
    INDEX idx_staff_interact_type (Interaction_Type)
);

-- Staff_Serves_Items: Staff serves specific Items
CREATE TABLE Staff_Serves_Items (
    Staff_ID INT,
    Item_ID INT,
    Times_Served INT DEFAULT 0,
    Last_Served DATETIME,
    PRIMARY KEY (Staff_ID, Item_ID),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    INDEX idx_serves_item (Item_ID)
);

-- Admin_Manages_Staff: Admin manages Staff
CREATE TABLE Admin_Manages_Staff (
    Admin_ID INT,
    Staff_ID INT,
    Assignment_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Staff_ID),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    INDEX idx_manages_staff (Staff_ID)
);

-- Admin_Manages_Items: Admin manages menu Items
CREATE TABLE Admin_Manages_Items (
    Admin_ID INT,
    Item_ID INT,
    Last_Modified DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Admin_ID, Item_ID),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    INDEX idx_manages_items (Item_ID),
    INDEX idx_manages_modified (Last_Modified)
);

-- Admin_Manages_Dining: Admin manages Dining Tables
CREATE TABLE Admin_Manages_Dining (
    Admin_ID INT,
    Table_Number INT,
    Assigned_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Table_Number),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    INDEX idx_manages_table (Table_Number)
);

SELECT '=== STEP 3: Relationship Tables Created ===' AS Status;

-- ============================================
-- VERIFICATION
-- ============================================

SELECT '=== DATABASE SETUP COMPLETE ===' AS Status;
SELECT DATABASE() AS Current_Database;

-- Show all tables
SELECT 'Tables Created:' AS Info;
SHOW TABLES;

SELECT '=== NEXT STEPS ===' AS Info;
SELECT 'Run the following files in order:' AS Message;
SELECT '1. triggers/create_triggers.sql' AS Step_1;
SELECT '2. procedures/01_order_procedures.sql' AS Step_2;
SELECT '3. procedures/02_table_procedures.sql' AS Step_3;
SELECT '4. procedures/03_customer_staff_procedures.sql' AS Step_4;
SELECT '5. procedures/04_reporting_procedures.sql' AS Step_5;
SELECT '6. views/create_views.sql' AS Step_6;
SELECT '7. sample_data/insert_sample_data.sql (optional)' AS Step_7;
