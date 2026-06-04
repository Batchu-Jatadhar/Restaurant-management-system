-- ============================================
-- TRIGGERS
-- Automated database actions
-- ============================================

USE restaurant_management;

DELIMITER //

-- ============================================
-- Trigger 1: Update Staff Rating After Feedback
-- ============================================
CREATE TRIGGER trg_Update_Staff_Rating
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN
    IF NEW.Staff_Rating IS NOT NULL THEN
        UPDATE Staff
        SET Rating = (
            SELECT ROUND(AVG(Staff_Rating), 2)
            FROM Feedback
            WHERE Staff_ID = NEW.Staff_ID 
            AND Staff_Rating IS NOT NULL
        )
        WHERE Staff_ID = NEW.Staff_ID;
    END IF;
END//

-- ============================================
-- Trigger 2: Validate Order Amount Before Insert
-- ============================================
CREATE TRIGGER trg_Validate_Order_Amount
BEFORE INSERT ON Orders
FOR EACH ROW
BEGIN
    IF NEW.Amount < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order amount cannot be negative';
    END IF;
END//

-- ============================================
-- Trigger 3: Auto-create Parcel Record for Parcel Orders
-- ============================================
CREATE TRIGGER trg_Create_Parcel_Record
AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    IF NEW.Order_Type = 'Parcel' THEN
        INSERT INTO Parcel (Order_ID, Customer_ID, Amount, Staff_ID)
        VALUES (NEW.Order_ID, NEW.Customer_ID, NEW.Amount, NEW.Staff_ID);
    END IF;
END//

-- ============================================
-- Trigger 4: Update Parcel Amount When Order Changes
-- ============================================
CREATE TRIGGER trg_Update_Parcel_Amount
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.Order_Type = 'Parcel' THEN
        UPDATE Parcel
        SET Amount = NEW.Amount
        WHERE Order_ID = NEW.Order_ID;
    END IF;
END//

-- ============================================
-- Trigger 5: Free Table When Order Completed
-- ============================================
CREATE TRIGGER trg_Free_Table_On_Complete
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Completed' AND OLD.Status != 'Completed' THEN
        UPDATE Dining_Tables dt
        SET dt.Customer_ID = NULL, 
            dt.Order_ID = NULL, 
            dt.Time = NULL
        WHERE dt.Order_ID = NEW.Order_ID;
    END IF;
END//

-- ============================================
-- Trigger 6: Prevent Double Booking of Tables
-- ============================================
CREATE TRIGGER trg_Prevent_Double_Booking
BEFORE INSERT ON Books_For
FOR EACH ROW
BEGIN
    DECLARE booking_count INT;
    
    -- Check if table is booked within 2 hours of the new booking
    SELECT COUNT(*) INTO booking_count
    FROM Books_For
    WHERE Table_Number = NEW.Table_Number
    AND ABS(TIMESTAMPDIFF(MINUTE, Booking_Time, NEW.Booking_Time)) < 120;
    
    IF booking_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Table already booked for this time slot';
    END IF;
END//

-- ============================================
-- Trigger 7: Validate Item Availability Before Adding to Order
-- ============================================
CREATE TRIGGER trg_Check_Item_Availability
BEFORE INSERT ON Order_Items
FOR EACH ROW
BEGIN
    DECLARE item_available BOOLEAN;
    
    SELECT Available INTO item_available
    FROM Items
    WHERE Item_ID = NEW.Item_ID;
    
    IF item_available = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot add unavailable item to order';
    END IF;
END//

-- ============================================
-- Trigger 8: Update Last Served Time for Staff Items
-- ============================================
CREATE TRIGGER trg_Update_Staff_Item_Serve_Time
AFTER INSERT ON Staff_Interacts_Order
FOR EACH ROW
BEGIN
    -- Update times served for all items in the order
    UPDATE Staff_Serves_Items ssi
    JOIN Order_Items oi ON ssi.Item_ID = oi.Item_ID
    SET ssi.Times_Served = ssi.Times_Served + oi.Quantity,
        ssi.Last_Served = NEW.Interaction_Time
    WHERE ssi.Staff_ID = NEW.Staff_ID
    AND oi.Order_ID = NEW.Order_ID;
END//

-- ============================================
-- Trigger 9: Log Admin Actions on Items
-- ============================================
CREATE TRIGGER trg_Log_Admin_Item_Changes
AFTER UPDATE ON Items
FOR EACH ROW
BEGIN
    -- Update last modified time in Admin_Manages_Items
    UPDATE Admin_Manages_Items
    SET Last_Modified = CURRENT_TIMESTAMP
    WHERE Item_ID = NEW.Item_ID;
END//

-- ============================================
-- Trigger 10: Validate Table Capacity
-- ============================================
CREATE TRIGGER trg_Validate_Table_Capacity
BEFORE INSERT ON Books_For
FOR EACH ROW
BEGIN
    DECLARE table_capacity INT;
    
    SELECT Total_People INTO table_capacity
    FROM Dining_Tables
    WHERE Table_Number = NEW.Table_Number;
    
    IF NEW.Number_Of_People > table_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Number of people exceeds table capacity';
    END IF;
END//

DELIMITER ;

SELECT 'Triggers created successfully' AS Status;
