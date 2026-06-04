-- ============================================
-- ENTITY TABLES
-- Core entities of the restaurant system
-- ============================================

USE restaurant_management;

-- ============================================
-- Customer Table
-- ============================================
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

-- ============================================
-- Dining Tables
-- ============================================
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

-- ============================================
-- Items Table (Menu Items)
-- ============================================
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

-- ============================================
-- Staff Table
-- ============================================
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

-- ============================================
-- Orders Table
-- ============================================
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

-- ============================================
-- Parcel Table (Takeout Orders)
-- ============================================
CREATE TABLE Parcel (
    Order_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Item_ID INT,
    Amount DECIMAL(10, 2) NOT NULL,
    Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Staff_ID INT, -- Staff who processes the parcel
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE SET NULL,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    INDEX idx_parcel_customer (Customer_ID),
    INDEX idx_parcel_staff (Staff_ID)
);

-- ============================================
-- Feedback Table
-- ============================================
CREATE TABLE Feedback (
    Feedback_ID INT PRIMARY KEY AUTO_INCREMENT,
    Customer_ID INT NOT NULL,
    Staff_ID INT,
    Order_ID INT,
    Item_ID INT, -- Feedback can be specific to an item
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

-- ============================================
-- Admin Table
-- ============================================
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

SELECT 'Entity tables created successfully' AS Status;
