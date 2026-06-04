-- ============================================
-- STORED PROCEDURES - TABLE MANAGEMENT
-- Procedures for handling dining tables and reservations
-- ============================================

USE restaurant_management;

DELIMITER //

-- ============================================
-- Procedure 1: Book Table
-- ============================================
CREATE PROCEDURE sp_Book_Table(
    IN p_customer_id INT,
    IN p_table_number INT,
    IN p_booking_time DATETIME,
    IN p_num_people INT
)
BEGIN
    DECLARE table_capacity INT;
    
    -- Check table capacity
    SELECT Total_People INTO table_capacity 
    FROM Dining_Tables 
    WHERE Table_Number = p_table_number;
    
    IF table_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Table does not exist';
    END IF;
    
    IF p_num_people > table_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Number of people exceeds table capacity';
    END IF;
    
    -- Create booking
    INSERT INTO Books_For (Customer_ID, Table_Number, Booking_Time, Number_Of_People)
    VALUES (p_customer_id, p_table_number, p_booking_time, p_num_people);
    
    SELECT CONCAT('Table #', p_table_number, ' booked for ', p_num_people, 
                  ' people at ', DATE_FORMAT(p_booking_time, '%Y-%m-%d %H:%i')) AS Message;
END//

-- ============================================
-- Procedure 2: Check In Customer to Table
-- ============================================
CREATE PROCEDURE sp_Check_In_Table(
    IN p_customer_id INT,
    IN p_table_number INT
)
BEGIN
    -- Record attendance
    INSERT INTO Attends_To (Customer_ID, Table_Number, Attendance_Time)
    VALUES (p_customer_id, p_table_number, NOW());
    
    -- Update table status
    UPDATE Dining_Tables
    SET Customer_ID = p_customer_id,
        Time = NOW()
    WHERE Table_Number = p_table_number;
    
    SELECT CONCAT('Customer checked in to Table #', p_table_number) AS Message;
END//

-- ============================================
-- Procedure 3: Assign Order to Table
-- ============================================
CREATE PROCEDURE sp_Assign_Order_To_Table(
    IN p_table_number INT,
    IN p_order_id INT
)
BEGIN
    -- Update dining table
    UPDATE Dining_Tables
    SET Order_ID = p_order_id
    WHERE Table_Number = p_table_number;
    
    -- Create relationship record
    INSERT INTO Table_Has_Order (Table_Number, Order_ID)
    VALUES (p_table_number, p_order_id)
    ON DUPLICATE KEY UPDATE Table_Number = Table_Number;
    
    SELECT CONCAT('Order #', p_order_id, ' assigned to Table #', p_table_number) AS Message;
END//

-- ============================================
-- Procedure 4: Clear Table
-- ============================================
CREATE PROCEDURE sp_Clear_Table(IN p_table_number INT)
BEGIN
    -- Clear table
    UPDATE Dining_Tables
    SET Customer_ID = NULL,
        Order_ID = NULL,
        Item_ID = NULL,
        Time = NULL
    WHERE Table_Number = p_table_number;
    
    SELECT CONCAT('Table #', p_table_number, ' cleared and ready for next customer') AS Message;
END//

-- ============================================
-- Procedure 5: Get Available Tables
-- ============================================
CREATE PROCEDURE sp_Get_Available_Tables(IN p_num_people INT)
BEGIN
    SELECT 
        Table_Number,
        Total_People AS Capacity,
        (Total_People - p_num_people) AS Extra_Seats
    FROM Dining_Tables
    WHERE Customer_ID IS NULL 
    AND Total_People >= p_num_people
    ORDER BY Total_People;
END//

-- ============================================
-- Procedure 6: Get Table Status
-- ============================================
CREATE PROCEDURE sp_Get_Table_Status(IN p_table_number INT)
BEGIN
    SELECT 
        dt.Table_Number,
        dt.Total_People AS Capacity,
        CASE 
            WHEN dt.Customer_ID IS NOT NULL THEN 'Occupied'
            ELSE 'Available'
        END AS Status,
        c.Name AS Customer_Name,
        dt.Time AS Occupied_Since,
        o.Order_ID,
        o.Amount AS Order_Amount,
        o.Status AS Order_Status
    FROM Dining_Tables dt
    LEFT JOIN Customer c ON dt.Customer_ID = c.Customer_ID
    LEFT JOIN Orders o ON dt.Order_ID = o.Order_ID
    WHERE dt.Table_Number = p_table_number;
END//

-- ============================================
-- Procedure 7: Get All Tables Overview
-- ============================================
CREATE PROCEDURE sp_Get_All_Tables_Overview()
BEGIN
    SELECT 
        dt.Table_Number,
        dt.Total_People AS Capacity,
        CASE 
            WHEN dt.Customer_ID IS NOT NULL THEN 'Occupied'
            ELSE 'Available'
        END AS Status,
        c.Name AS Customer,
        TIMESTAMPDIFF(MINUTE, dt.Time, NOW()) AS Minutes_Occupied,
        o.Order_ID,
        o.Status AS Order_Status
    FROM Dining_Tables dt
    LEFT JOIN Customer c ON dt.Customer_ID = c.Customer_ID
    LEFT JOIN Orders o ON dt.Order_ID = o.Order_ID
    ORDER BY dt.Table_Number;
END//

-- ============================================
-- Procedure 8: Get Customer Bookings
-- ============================================
CREATE PROCEDURE sp_Get_Customer_Bookings(IN p_customer_id INT)
BEGIN
    SELECT 
        bf.Table_Number,
        dt.Total_People AS Table_Capacity,
        bf.Booking_Time,
        bf.Number_Of_People,
        CASE 
            WHEN bf.Booking_Time > NOW() THEN 'Upcoming'
            WHEN bf.Booking_Time <= NOW() 
                 AND DATE(bf.Booking_Time) = CURDATE() THEN 'Today'
            ELSE 'Past'
        END AS Booking_Status
    FROM Books_For bf
    JOIN Dining_Tables dt ON bf.Table_Number = dt.Table_Number
    WHERE bf.Customer_ID = p_customer_id
    ORDER BY bf.Booking_Time DESC;
END//

-- ============================================
-- Procedure 9: Cancel Booking
-- ============================================
CREATE PROCEDURE sp_Cancel_Booking(
    IN p_customer_id INT,
    IN p_table_number INT,
    IN p_booking_time DATETIME
)
BEGIN
    DELETE FROM Books_For
    WHERE Customer_ID = p_customer_id
    AND Table_Number = p_table_number
    AND Booking_Time = p_booking_time;
    
    IF ROW_COUNT() > 0 THEN
        SELECT CONCAT('Booking cancelled for Table #', p_table_number) AS Message;
    ELSE
        SELECT 'No matching booking found' AS Message;
    END IF;
END//

DELIMITER ;

SELECT 'Table management procedures created successfully' AS Status;
