-- ============================================
-- STORED PROCEDURES - CUSTOMER & STAFF MANAGEMENT
-- Procedures for managing customers and staff
-- ============================================

USE restaurant_management;

DELIMITER //

-- ============================================
-- CUSTOMER PROCEDURES
-- ============================================

-- Procedure 1: Register New Customer
CREATE PROCEDURE sp_Register_Customer(
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(255)
)
BEGIN
    INSERT INTO Customer (Name, Phone, Email, Password)
    VALUES (p_name, p_phone, p_email, p_password);
    
    SELECT LAST_INSERT_ID() AS New_Customer_ID,
           CONCAT('Customer ', p_name, ' registered successfully') AS Message;
END//

-- Procedure 2: Get Customer Order History
CREATE PROCEDURE sp_Get_Customer_Orders(IN p_customer_id INT)
BEGIN
    SELECT 
        o.Order_ID,
        o.Time AS Order_Time,
        o.Order_Type,
        o.Amount,
        o.Status,
        s.Name AS Served_By,
        GROUP_CONCAT(CONCAT(i.Item_Name, ' (', oi.Quantity, ')') 
                     SEPARATOR ', ') AS Items
    FROM Orders o
    LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
    LEFT JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
    LEFT JOIN Items i ON oi.Item_ID = i.Item_ID
    WHERE o.Customer_ID = p_customer_id
    GROUP BY o.Order_ID, o.Time, o.Order_Type, o.Amount, o.Status, s.Name
    ORDER BY o.Time DESC;
END//

-- Procedure 3: Get Customer Statistics
CREATE PROCEDURE sp_Get_Customer_Stats(IN p_customer_id INT)
BEGIN
    SELECT 
        c.Customer_ID,
        c.Name,
        c.Email,
        c.Phone,
        COUNT(DISTINCT o.Order_ID) AS Total_Orders,
        SUM(o.Amount) AS Total_Spent,
        AVG(o.Amount) AS Average_Order_Value,
        MAX(o.Time) AS Last_Order_Date,
        COUNT(DISTINCT f.Feedback_ID) AS Feedbacks_Given,
        AVG(f.Staff_Rating) AS Avg_Staff_Rating_Given,
        AVG(f.Item_Rating) AS Avg_Item_Rating_Given
    FROM Customer c
    LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID
    LEFT JOIN Feedback f ON c.Customer_ID = f.Customer_ID
    WHERE c.Customer_ID = p_customer_id
    GROUP BY c.Customer_ID, c.Name, c.Email, c.Phone;
END//

-- Procedure 4: Update Customer Profile
CREATE PROCEDURE sp_Update_Customer_Profile(
    IN p_customer_id INT,
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_email VARCHAR(100)
)
BEGIN
    UPDATE Customer
    SET Name = COALESCE(p_name, Name),
        Phone = COALESCE(p_phone, Phone),
        Email = COALESCE(p_email, Email)
    WHERE Customer_ID = p_customer_id;
    
    SELECT CONCAT('Customer profile updated successfully') AS Message;
END//

-- ============================================
-- STAFF PROCEDURES
-- ============================================

-- Procedure 5: Add New Staff
CREATE PROCEDURE sp_Add_Staff(
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_email VARCHAR(100)
)
BEGIN
    INSERT INTO Staff (Name, Phone, Email)
    VALUES (p_name, p_phone, p_email);
    
    SELECT LAST_INSERT_ID() AS New_Staff_ID,
           CONCAT('Staff member ', p_name, ' added successfully') AS Message;
END//

-- Procedure 6: Assign Staff to Order
CREATE PROCEDURE sp_Assign_Staff_To_Order(
    IN p_staff_id INT,
    IN p_order_id INT,
    IN p_interaction_type ENUM('Serves', 'Prepares', 'Delivers')
)
BEGIN
    -- Insert into Staff_Interacts_Order
    INSERT INTO Staff_Interacts_Order (Staff_ID, Order_ID, Interaction_Type)
    VALUES (p_staff_id, p_order_id, p_interaction_type)
    ON DUPLICATE KEY UPDATE Interaction_Type = p_interaction_type;
    
    -- Update Orders table
    UPDATE Orders
    SET Staff_ID = p_staff_id
    WHERE Order_ID = p_order_id;
    
    SELECT CONCAT('Staff #', p_staff_id, ' assigned to Order #', p_order_id) AS Message;
END//

-- Procedure 7: Get Staff Performance Report
CREATE PROCEDURE sp_Staff_Performance_Report(IN p_staff_id INT)
BEGIN
    SELECT 
        s.Staff_ID,
        s.Name,
        s.Phone,
        s.Email,
        s.Rating AS Overall_Rating,
        s.Hire_Date,
        COUNT(DISTINCT sio.Order_ID) AS Orders_Handled,
        SUM(o.Amount) AS Revenue_Generated,
        AVG(o.Amount) AS Avg_Order_Value,
        COUNT(DISTINCT f.Feedback_ID) AS Feedbacks_Received,
        AVG(f.Staff_Rating) AS Avg_Feedback_Rating,
        COUNT(DISTINCT ssi.Item_ID) AS Different_Items_Served,
        SUM(ssi.Times_Served) AS Total_Items_Served
    FROM Staff s
    LEFT JOIN Staff_Interacts_Order sio ON s.Staff_ID = sio.Staff_ID
    LEFT JOIN Orders o ON sio.Order_ID = o.Order_ID AND o.Status = 'Completed'
    LEFT JOIN Feedback f ON s.Staff_ID = f.Staff_ID
    LEFT JOIN Staff_Serves_Items ssi ON s.Staff_ID = ssi.Staff_ID
    WHERE s.Staff_ID = p_staff_id
    GROUP BY s.Staff_ID, s.Name, s.Phone, s.Email, s.Rating, s.Hire_Date;
END//

-- Procedure 8: Get All Active Staff
CREATE PROCEDURE sp_Get_All_Active_Staff()
BEGIN
    SELECT 
        Staff_ID,
        Name,
        Phone,
        Email,
        Rating,
        Hire_Date,
        DATEDIFF(CURDATE(), Hire_Date) AS Days_Employed
    FROM Staff
    WHERE Active = TRUE
    ORDER BY Rating DESC, Name;
END//

-- Procedure 9: Update Staff Rating Manually
CREATE PROCEDURE sp_Update_Staff_Rating(
    IN p_staff_id INT,
    IN p_new_rating DECIMAL(3,2)
)
BEGIN
    IF p_new_rating < 0 OR p_new_rating > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rating must be between 0 and 5';
    END IF;
    
    UPDATE Staff
    SET Rating = p_new_rating
    WHERE Staff_ID = p_staff_id;
    
    SELECT CONCAT('Staff rating updated to ', p_new_rating) AS Message;
END//

-- Procedure 10: Deactivate Staff
CREATE PROCEDURE sp_Deactivate_Staff(IN p_staff_id INT)
BEGIN
    UPDATE Staff
    SET Active = FALSE
    WHERE Staff_ID = p_staff_id;
    
    SELECT CONCAT('Staff member deactivated') AS Message;
END//

-- ============================================
-- FEEDBACK PROCEDURES
-- ============================================

-- Procedure 11: Submit Feedback
CREATE PROCEDURE sp_Submit_Feedback(
    IN p_customer_id INT,
    IN p_order_id INT,
    IN p_staff_id INT,
    IN p_item_id INT,
    IN p_staff_rating DECIMAL(3,2),
    IN p_item_rating DECIMAL(3,2),
    IN p_comments TEXT
)
BEGIN
    INSERT INTO Feedback (Customer_ID, Order_ID, Staff_ID, Item_ID, 
                         Staff_Rating, Item_Rating, Comments)
    VALUES (p_customer_id, p_order_id, p_staff_id, p_item_id, 
            p_staff_rating, p_item_rating, p_comments);
    
    SELECT LAST_INSERT_ID() AS Feedback_ID,
           'Feedback submitted successfully' AS Message;
END//

-- Procedure 12: Get Feedback for Order
CREATE PROCEDURE sp_Get_Order_Feedback(IN p_order_id INT)
BEGIN
    SELECT 
        f.Feedback_ID,
        c.Name AS Customer_Name,
        s.Name AS Staff_Name,
        i.Item_Name,
        f.Staff_Rating,
        f.Item_Rating,
        f.Comments,
        f.Feedback_Date
    FROM Feedback f
    JOIN Customer c ON f.Customer_ID = c.Customer_ID
    LEFT JOIN Staff s ON f.Staff_ID = s.Staff_ID
    LEFT JOIN Items i ON f.Item_ID = i.Item_ID
    WHERE f.Order_ID = p_order_id;
END//

DELIMITER ;

SELECT 'Customer and staff management procedures created successfully' AS Status;
