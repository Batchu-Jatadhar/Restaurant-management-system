-- ============================================
-- SAMPLE DATA
-- Test data for development and testing
-- ============================================

USE restaurant_management;

-- ============================================
-- Insert Customers
-- ============================================
INSERT INTO Customer (Name, Phone, Email, Password) VALUES
('John Doe', '1234567890', 'john@email.com', SHA2('password123', 256)),
('Jane Smith', '2345678901', 'jane@email.com', SHA2('password123', 256)),
('Mike Johnson', '3456789012', 'mike@email.com', SHA2('password123', 256)),
('Sarah Williams', '4567890123', 'sarah@email.com', SHA2('password123', 256)),
('David Brown', '5678901234', 'david@email.com', SHA2('password123', 256)),
('Emily Davis', '6789012345', 'emily@email.com', SHA2('password123', 256)),
('Robert Miller', '7890123456', 'robert@email.com', SHA2('password123', 256)),
('Lisa Anderson', '8901234567', 'lisa@email.com', SHA2('password123', 256)),
('James Wilson', '9012345678', 'james@email.com', SHA2('password123', 256)),
('Maria Garcia', '0123456789', 'maria@email.com', SHA2('password123', 256));

-- ============================================
-- Insert Dining Tables
-- ============================================
INSERT INTO Dining_Tables (Table_Number, Total_People, Time, Customer_ID, Order_ID, Item_ID) VALUES
(1, 4, NULL, NULL, NULL, NULL),
(2, 2, NULL, NULL, NULL, NULL),
(3, 6, NULL, NULL, NULL, NULL),
(4, 4, NULL, NULL, NULL, NULL),
(5, 2, NULL, NULL, NULL, NULL),
(6, 8, NULL, NULL, NULL, NULL),
(7, 4, NULL, NULL, NULL, NULL),
(8, 2, NULL, NULL, NULL, NULL),
(9, 6, NULL, NULL, NULL, NULL),
(10, 4, NULL, NULL, NULL, NULL);

-- ============================================
-- Insert Menu Items
-- ============================================
INSERT INTO Items (Item_Name, Category, Price) VALUES
-- Main Course
('Margherita Pizza', 'Main Course', 12.99),
('Grilled Chicken', 'Main Course', 15.99),
('Pasta Carbonara', 'Main Course', 13.99),
('Burger Deluxe', 'Main Course', 11.99),
('Steak', 'Main Course', 24.99),
('Fish and Chips', 'Main Course', 14.99),
('Vegetable Stir Fry', 'Main Course', 10.99),
('BBQ Ribs', 'Main Course', 18.99),

-- Appetizers
('Caesar Salad', 'Appetizer', 7.99),
('Garlic Bread', 'Appetizer', 5.49),
('Spring Rolls', 'Appetizer', 6.99),
('Chicken Wings', 'Appetizer', 8.99),
('Nachos', 'Appetizer', 7.49),

-- Sides
('French Fries', 'Side', 4.99),
('Mashed Potatoes', 'Side', 4.49),
('Onion Rings', 'Side', 5.49),
('Coleslaw', 'Side', 3.99),

-- Desserts
('Chocolate Cake', 'Dessert', 6.99),
('Ice Cream', 'Dessert', 5.99),
('Tiramisu', 'Dessert', 7.49),
('Cheesecake', 'Dessert', 6.49),
('Brownie', 'Dessert', 5.49),

-- Beverages
('Iced Tea', 'Beverage', 2.99),
('Coffee', 'Beverage', 3.99),
('Lemonade', 'Beverage', 2.49),
('Soft Drink', 'Beverage', 2.99),
('Fresh Juice', 'Beverage', 4.49),
('Milkshake', 'Beverage', 5.99);

-- ============================================
-- Insert Staff
-- ============================================
INSERT INTO Staff (Name, Phone, Email, Rating) VALUES
('Alice Cooper', '9876543210', 'alice@restaurant.com', 4.5),
('Bob Martin', '8765432109', 'bob@restaurant.com', 4.2),
('Carol Davis', '7654321098', 'carol@restaurant.com', 4.8),
('Dan Wilson', '6543210987', 'dan@restaurant.com', 4.0),
('Eva Green', '5432109876', 'eva@restaurant.com', 4.6),
('Frank Miller', '4321098765', 'frank@restaurant.com', 4.3),
('Grace Lee', '3210987654', 'grace@restaurant.com', 4.7),
('Henry Taylor', '2109876543', 'henry@restaurant.com', 4.1),
('Iris Moore', '1098765432', 'iris@restaurant.com', 4.4),
('Jack White', '0987654321', 'jack@restaurant.com', 4.9);

-- ============================================
-- Insert Admin
-- ============================================
INSERT INTO Admin (Phone, Email, Role, Password) VALUES
('1111111111', 'admin@restaurant.com', 'Super Admin', SHA2('admin123', 256)),
('2222222222', 'manager@restaurant.com', 'Manager', SHA2('manager123', 256)),
('3333333333', 'supervisor@restaurant.com', 'Supervisor', SHA2('supervisor123', 256));

-- ============================================
-- Insert Sample Orders
-- ============================================
INSERT INTO Orders (Amount, Customer_ID, Staff_ID, Order_Type, Status, Time) VALUES
(35.97, 1, 1, 'Dine-in', 'Completed', '2026-02-08 12:30:00'),
(28.98, 2, 2, 'Parcel', 'Completed', '2026-02-08 13:15:00'),
(42.96, 3, 3, 'Dine-in', 'Completed', '2026-02-08 14:00:00'),
(19.98, 4, 1, 'Parcel', 'Completed', '2026-02-08 15:30:00'),
(51.95, 5, 2, 'Dine-in', 'Completed', '2026-02-08 18:00:00'),
(67.94, 1, 3, 'Dine-in', 'Completed', '2026-02-08 19:30:00'),
(33.47, 2, 4, 'Parcel', 'Completed', '2026-02-09 11:00:00'),
(45.96, 3, 5, 'Dine-in', 'Served', '2026-02-09 12:30:00'),
(38.92, 6, 1, 'Dine-in', 'Preparing', '2026-02-09 13:00:00'),
(22.47, 7, 2, 'Parcel', 'Ready', '2026-02-09 13:30:00');

-- ============================================
-- Insert Order Items
-- ============================================
INSERT INTO Order_Items (Order_ID, Item_ID, Quantity) VALUES
-- Order 1
(1, 1, 2), (1, 23, 2),
-- Order 2
(2, 3, 1), (2, 9, 1), (2, 23, 1),
-- Order 3
(3, 4, 2), (3, 18, 2), (3, 24, 2),
-- Order 4
(4, 8, 1), (4, 14, 1), (4, 25, 1),
-- Order 5
(5, 1, 1), (5, 3, 1), (5, 5, 1), (5, 24, 2),
-- Order 6
(6, 5, 2), (6, 9, 2), (6, 20, 1),
-- Order 7
(7, 4, 1), (7, 11, 2), (7, 19, 1),
-- Order 8
(8, 1, 1), (8, 3, 1), (8, 18, 2), (8, 23, 2),
-- Order 9
(9, 2, 2), (9, 14, 2), (9, 26, 1),
-- Order 10
(10, 7, 1), (10, 12, 1), (10, 24, 1);

-- ============================================
-- Insert Bookings
-- ============================================
INSERT INTO Books_For (Customer_ID, Table_Number, Booking_Time, Number_Of_People) VALUES
(1, 1, '2026-02-10 18:00:00', 4),
(3, 3, '2026-02-10 19:00:00', 6),
(5, 4, '2026-02-10 20:00:00', 4),
(2, 2, '2026-02-11 18:30:00', 2),
(4, 5, '2026-02-11 19:30:00', 2),
(6, 6, '2026-02-11 19:00:00', 8),
(7, 7, '2026-02-12 18:00:00', 4),
(8, 8, '2026-02-12 20:00:00', 2);

-- ============================================
-- Insert Attendance Records
-- ============================================
INSERT INTO Attends_To (Customer_ID, Table_Number, Attendance_Time) VALUES
(1, 1, '2026-02-08 12:25:00'),
(3, 3, '2026-02-08 13:55:00'),
(5, 4, '2026-02-08 17:55:00'),
(1, 1, '2026-02-08 19:25:00'),
(3, 3, '2026-02-09 12:25:00');

-- ============================================
-- Insert Table Orders
-- ============================================
INSERT INTO Table_Has_Order (Table_Number, Order_ID) VALUES
(1, 1),
(3, 3),
(4, 5),
(1, 6),
(3, 8);

-- ============================================
-- Insert Staff Interactions
-- ============================================
INSERT INTO Staff_Interacts_Order (Staff_ID, Order_ID, Interaction_Type) VALUES
(1, 1, 'Serves'),
(2, 2, 'Delivers'),
(3, 3, 'Serves'),
(1, 4, 'Delivers'),
(2, 5, 'Serves'),
(3, 6, 'Serves'),
(4, 7, 'Delivers'),
(5, 8, 'Serves'),
(1, 9, 'Prepares'),
(2, 10, 'Delivers');

-- ============================================
-- Insert Staff Serves Items
-- ============================================
INSERT INTO Staff_Serves_Items (Staff_ID, Item_ID, Times_Served) VALUES
(1, 1, 5), (1, 3, 3), (1, 8, 2),
(2, 3, 4), (2, 4, 6), (2, 9, 3),
(3, 1, 3), (3, 4, 5), (3, 5, 2),
(4, 4, 2), (4, 11, 3),
(5, 1, 2), (5, 3, 2), (5, 18, 4);

-- ============================================
-- Insert Admin Management Records
-- ============================================
INSERT INTO Admin_Manages_Staff (Admin_ID, Staff_ID) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
(1, 6), (1, 7), (1, 8), (1, 9), (1, 10),
(2, 1), (2, 3), (2, 5), (2, 7), (2, 9),
(3, 2), (3, 4), (3, 6), (3, 8), (3, 10);

INSERT INTO Admin_Manages_Items (Admin_ID, Item_ID) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
(2, 6), (2, 7), (2, 8), (2, 9), (2, 10),
(1, 11), (1, 12), (1, 13), (1, 14), (1, 15),
(2, 16), (2, 17), (2, 18), (2, 19), (2, 20);

INSERT INTO Admin_Manages_Dining (Admin_ID, Table_Number) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),
(2, 6), (2, 7), (2, 8), (2, 9), (2, 10);

-- ============================================
-- Insert Feedback
-- ============================================
INSERT INTO Feedback (Customer_ID, Staff_ID, Order_ID, Item_ID, Staff_Rating, Item_Rating, Comments) VALUES
(1, 1, 1, 1, 4.5, 4.8, 'Great service and delicious pizza!'),
(2, 2, 2, 3, 4.0, 4.5, 'Food was good, delivery was quick'),
(3, 3, 3, 4, 5.0, 4.7, 'Excellent pasta and service'),
(1, 3, 6, 5, 4.8, 5.0, 'Best steak I have had!'),
(2, 4, 7, 4, 4.2, 4.3, 'Good pasta, timely delivery'),
(4, 1, 4, 8, 4.3, 4.6, 'Burger was tasty'),
(5, 2, 5, 3, 4.7, 4.9, 'Amazing grilled chicken!'),
(3, 5, 8, 1, 4.6, 4.5, 'Pizza was good, could be better');

SELECT 'Sample data inserted successfully' AS Status;
SELECT 
    (SELECT COUNT(*) FROM Customer) AS Total_Customers,
    (SELECT COUNT(*) FROM Items) AS Total_Items,
    (SELECT COUNT(*) FROM Staff) AS Total_Staff,
    (SELECT COUNT(*) FROM Orders) AS Total_Orders,
    (SELECT COUNT(*) FROM Feedback) AS Total_Feedback;
