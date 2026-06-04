-- ============================================
-- RELATIONSHIP TABLES
-- Many-to-Many relationships between entities
-- ============================================

USE restaurant_management;

-- ============================================
-- Order_Items: Orders "Has" Items
-- ============================================
CREATE TABLE Order_Items (
    Order_ID INT,
    Item_ID INT,
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    PRIMARY KEY (Order_ID, Item_ID),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    FOREIGN KEY (Item_ID) REFERENCES Items(Item_ID) ON DELETE CASCADE,
    INDEX idx_order_items_item (Item_ID)
);

-- ============================================
-- Books_For: Customer books Dining Table
-- ============================================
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

-- ============================================
-- Attends_To: Customer attends Dining Table
-- ============================================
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

-- ============================================
-- Table_Has_Order: Dining Table has Orders
-- ============================================
CREATE TABLE Table_Has_Order (
    Table_Number INT,
    Order_ID INT,
    PRIMARY KEY (Table_Number, Order_ID),
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    INDEX idx_table_order (Order_ID)
);

-- ============================================
-- Staff_Interacts_Order: Staff serves/interacts with Orders
-- ============================================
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

-- ============================================
-- Staff_Serves_Items: Staff serves specific Items
-- ============================================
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

-- ============================================
-- Admin_Manages_Staff: Admin manages Staff
-- ============================================
CREATE TABLE Admin_Manages_Staff (
    Admin_ID INT,
    Staff_ID INT,
    Assignment_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Staff_ID),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON DELETE CASCADE,
    INDEX idx_manages_staff (Staff_ID)
);

-- ============================================
-- Admin_Manages_Items: Admin manages menu Items
-- ============================================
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

-- ============================================
-- Admin_Manages_Dining: Admin manages Dining Tables
-- ============================================
CREATE TABLE Admin_Manages_Dining (
    Admin_ID INT,
    Table_Number INT,
    Assigned_Date DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Admin_ID, Table_Number),
    FOREIGN KEY (Admin_ID) REFERENCES Admin(Admin_ID) ON DELETE CASCADE,
    FOREIGN KEY (Table_Number) REFERENCES Dining_Tables(Table_Number) ON DELETE CASCADE,
    INDEX idx_manages_table (Table_Number)
);

SELECT 'Relationship tables created successfully' AS Status;
