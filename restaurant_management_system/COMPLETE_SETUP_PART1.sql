-- ============================================
-- COMPLETE INSTALLATION - ALL IN ONE FILE
-- Run this entire file in VS Code MySQL extension
-- ============================================

-- Create Database and Tables
DROP DATABASE IF EXISTS restaurant_management;
CREATE DATABASE restaurant_management;
USE restaurant_management;

-- Entity Tables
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

-- Relationship Tables
CREATE TABLE Order_Items (
    Order_ID INT,
    Item_ID INT,
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    PRIMARY KEY (Order_ID, Item_ID),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    INDEX idx_order_items_item (Item_ID)
);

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

CREATE TABLE Table_Has_Order (
    Table_Number INT,
    Order_ID INT,
    PRIMARY KEY (Table_Number, Order_ID),
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    INDEX idx_table_order (Order_ID)
);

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

CREATE TABLE Admin_Manages_Staff (
    Admin_ID INT,
    Staff_ID INT,
    Assignment_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Staff_ID),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    INDEX idx_manages_staff (Staff_ID)
);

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

CREATE TABLE Admin_Manages_Dining (
    Admin_ID INT,
    Table_Number INT,
    Assigned_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Table_Number),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    INDEX idx_manages_table (Table_Number)
);

-- Upgrade Tables
CREATE TABLE Audit_Log (
    Log_ID BIGINT PRIMARY KEY AUTO_INCREMENT,
    Table_Name VARCHAR(50) NOT NULL,
    Record_ID INT NOT NULL,
    Action ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    Old_Values JSON,
    New_Values JSON,
    Changed_By VARCHAR(100),
    Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_table (Table_Name),
    INDEX idx_audit_time (Changed_At),
    INDEX idx_audit_record (Table_Name, Record_ID)
);

CREATE TABLE User_Sessions (
    Session_ID VARCHAR(64) PRIMARY KEY,
    User_Type ENUM('Customer', 'Staff', 'Admin') NOT NULL,
    User_ID INT NOT NULL,
    Login_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Last_Activity DATETIME DEFAULT CURRENT_TIMESTAMP,
    IP_Address VARCHAR(45),
    Expires_At DATETIME NOT NULL,
    INDEX idx_session_expiry (Expires_At),
    INDEX idx_session_user (User_Type, User_ID)
);

CREATE TABLE Roles (
    Role_ID INT PRIMARY KEY AUTO_INCREMENT,
    Role_Name VARCHAR(50) UNIQUE NOT NULL,
    Permissions JSON NOT NULL,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Staff_Roles (
    Staff_ID INT,
    Role_ID INT,
    Assigned_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (Staff_ID, Role_ID),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    FOREIGN KEY (Role_ID) REFERENCES Roles(Role_ID) ON DELETE CASCADE
);

CREATE TABLE Ingredients (
    Ingredient_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Unit VARCHAR(20) NOT NULL,
    Current_Stock DECIMAL(10,2) NOT NULL DEFAULT 0,
    Min_Stock_Level DECIMAL(10,2) NOT NULL,
    Unit_Cost DECIMAL(10,2) NOT NULL,
    Supplier VARCHAR(100),
    Last_Restocked DATETIME,
    INDEX idx_ingredient_stock (Current_Stock),
    INDEX idx_ingredient_name (Name)
);

CREATE TABLE Recipe (
    Item_ID INT,
    Ingredient_ID INT,
    Quantity_Required DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (Item_ID, Ingredient_ID),
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    FOREIGN KEY (Ingredient_ID) REFERENCES Ingredients(Ingredient_ID) ON DELETE CASCADE
);

CREATE TABLE Stock_Alerts (
    Alert_ID INT PRIMARY KEY AUTO_INCREMENT,
    Ingredient_ID INT NOT NULL,
    Alert_Type ENUM('Low Stock', 'Out of Stock', 'Expiring Soon') NOT NULL,
    Alert_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Resolved BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (Ingredient_ID) REFERENCES Ingredients(Ingredient_ID),
    INDEX idx_alert_resolved (Resolved)
);

CREATE TABLE Payments (
    Payment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Order_ID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method ENUM('Cash', 'Card', 'UPI', 'Wallet') NOT NULL,
    Transaction_ID VARCHAR(100),
    Payment_Status ENUM('Pending', 'Completed', 'Failed', 'Refunded') DEFAULT 'Pending',
    Payment_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    Processed_By INT,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Processed_By) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    INDEX idx_payment_order (Order_ID),
    INDEX idx_payment_status (Payment_Status),
    INDEX idx_payment_method (Payment_Method)
);

CREATE TABLE Refunds (
    Refund_ID INT PRIMARY KEY AUTO_INCREMENT,
    Payment_ID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Reason TEXT,
    Refund_Date DATETIME DEFAULT CURRENT_TIMESTAMP,
    Processed_By INT,
    Status ENUM('Pending', 'Approved', 'Completed', 'Rejected') DEFAULT 'Pending',
    FOREIGN KEY (Payment_ID) REFERENCES Payments(Payment_ID) ON DELETE CASCADE,
    FOREIGN KEY (Processed_By) REFERENCES Staff(Staff_ID) ON DELETE SET NULL,
    INDEX idx_refund_status (Status)
);

-- Performance Indexes
CREATE INDEX idx_orders_customer_time ON Orders(Customer_ID, Time);
CREATE INDEX idx_orders_status_time ON Orders(Status, Time);
CREATE INDEX idx_orders_type_status ON Orders(Order_Type, Status);
CREATE INDEX idx_feedback_date_rating ON Feedback(Feedback_Date, Staff_Rating);
CREATE INDEX idx_feedback_item_rating ON Feedback(Item_ID, Item_Rating);
CREATE INDEX idx_order_items_composite ON Order_Items(Order_ID, Item_ID, Quantity);
ALTER TABLE Items ADD FULLTEXT INDEX ft_item_search (Item_Name, Category);
CREATE INDEX idx_staff_active_rating ON Staff(Active, Rating, Hire_Date);

-- Insert Default Roles
INSERT INTO Roles (Role_Name, Permissions) VALUES
('Manager', '{"orders": "all", "staff": "all", "reports": "all", "items": "all"}'),
('Waiter', '{"orders": "create,read,update", "tables": "read,update"}'),
('Chef', '{"orders": "read", "items": "read", "kitchen": "all"}'),
('Cashier', '{"orders": "read", "payments": "all", "reports": "read"}');

SELECT '=== DATABASE CREATED SUCCESSFULLY ===' AS Status;
SELECT 'Now run: triggers_procedures_views.sql' AS Next_Step;
