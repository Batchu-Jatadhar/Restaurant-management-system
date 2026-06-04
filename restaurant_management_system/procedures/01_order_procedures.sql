-- ============================================
-- STORED PROCEDURES - ORDER MANAGEMENT
-- Procedures for handling orders
-- ============================================

USE restaurant_management;

DELIMITER //

-- ============================================
-- Procedure 1: Place New Order
-- ============================================
CREATE PROCEDURE sp_Place_Order(
    IN p_customer_id INT,
    IN p_staff_id INT,
    IN p_order_type ENUM('Dine-in', 'Parcel')
)
BEGIN
    DECLARE new_order_id INT;
    
    -- Insert new order
    INSERT INTO Orders (Amount, Customer_ID, Staff_ID, Order_Type, Status)
    VALUES (0.00, p_customer_id, p_staff_id, p_order_type, 'Pending');
    
    SET new_order_id = LAST_INSERT_ID();
    
    -- Create staff interaction record
    INSERT INTO Staff_Interacts_Order (Staff_ID, Order_ID, Interaction_Type)
    VALUES (p_staff_id, new_order_id, 
            CASE WHEN p_order_type = 'Parcel' THEN 'Delivers' ELSE 'Serves' END);
    
    SELECT new_order_id AS New_Order_ID, 
           'Order created successfully' AS Message;
END//

-- ============================================
-- Procedure 2: Add Item to Order
-- ============================================
CREATE PROCEDURE sp_Add_Item_To_Order(
    IN p_order_id INT,
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE item_price DECIMAL(10,2);
    DECLARE item_available BOOLEAN;
    DECLARE item_name VARCHAR(100);
    
    -- Check if item exists and is available
    SELECT Price, Available, Item_Name 
    INTO item_price, item_available, item_name
    FROM Items 
    WHERE Item_ID = p_item_id;
    
    IF item_available = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Item is not available';
    END IF;
    
    -- Insert or update order item
    INSERT INTO Order_Items (Order_ID, Item_ID, Quantity)
    VALUES (p_order_id, p_item_id, p_quantity)
    ON DUPLICATE KEY UPDATE Quantity = Quantity + p_quantity;
    
    -- Update order total
    UPDATE Orders 
    SET Amount = (
        SELECT SUM(i.Price * oi.Quantity)
        FROM Order_Items oi
        JOIN Items i ON oi.Item_ID = i.Item_ID
        WHERE oi.Order_ID = p_order_id
    )
    WHERE Order_ID = p_order_id;
    
    SELECT CONCAT('Added ', p_quantity, ' x ', item_name, ' to Order #', p_order_id) AS Message;
END//

-- ============================================
-- Procedure 3: Remove Item from Order
-- ============================================
CREATE PROCEDURE sp_Remove_Item_From_Order(
    IN p_order_id INT,
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE current_quantity INT;
    
    -- Get current quantity
    SELECT Quantity INTO current_quantity
    FROM Order_Items
    WHERE Order_ID = p_order_id AND Item_ID = p_item_id;
    
    IF current_quantity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Item not found in order';
    END IF;
    
    IF current_quantity <= p_quantity THEN
        -- Remove item completely
        DELETE FROM Order_Items
        WHERE Order_ID = p_order_id AND Item_ID = p_item_id;
    ELSE
        -- Reduce quantity
        UPDATE Order_Items
        SET Quantity = Quantity - p_quantity
        WHERE Order_ID = p_order_id AND Item_ID = p_item_id;
    END IF;
    
    -- Update order total
    UPDATE Orders 
    SET Amount = COALESCE((
        SELECT SUM(i.Price * oi.Quantity)
        FROM Order_Items oi
        JOIN Items i ON oi.Item_ID = i.Item_ID
        WHERE oi.Order_ID = p_order_id
    ), 0)
    WHERE Order_ID = p_order_id;
    
    SELECT CONCAT('Removed ', p_quantity, ' item(s) from Order #', p_order_id) AS Message;
END//

-- ============================================
-- Procedure 4: Update Order Status
-- ============================================
CREATE PROCEDURE sp_Update_Order_Status(
    IN p_order_id INT,
    IN p_new_status ENUM('Pending', 'Preparing', 'Ready', 'Served', 'Completed')
)
BEGIN
    DECLARE old_status VARCHAR(20);
    
    -- Get current status
    SELECT Status INTO old_status
    FROM Orders
    WHERE Order_ID = p_order_id;
    
    -- Update status
    UPDATE Orders 
    SET Status = p_new_status
    WHERE Order_ID = p_order_id;
    
    SELECT CONCAT('Order #', p_order_id, ' status updated from ', 
                  old_status, ' to ', p_new_status) AS Message;
END//

-- ============================================
-- Procedure 5: Cancel Order
-- ============================================
CREATE PROCEDURE sp_Cancel_Order(
    IN p_order_id INT,
    IN p_reason TEXT
)
BEGIN
    DECLARE order_status VARCHAR(20);
    
    -- Check current status
    SELECT Status INTO order_status
    FROM Orders
    WHERE Order_ID = p_order_id;
    
    IF order_status IN ('Served', 'Completed') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot cancel completed or served orders';
    END IF;
    
    -- Delete order (cascade will handle related records)
    DELETE FROM Orders WHERE Order_ID = p_order_id;
    
    SELECT CONCAT('Order #', p_order_id, ' cancelled. Reason: ', p_reason) AS Message;
END//

-- ============================================
-- Procedure 6: Get Order Details
-- ============================================
CREATE PROCEDURE sp_Get_Order_Details(IN p_order_id INT)
BEGIN
    -- Order header
    SELECT 
        o.Order_ID,
        o.Time AS Order_Time,
        o.Order_Type,
        o.Status,
        o.Amount,
        c.Name AS Customer_Name,
        c.Phone AS Customer_Phone,
        s.Name AS Staff_Name
    FROM Orders o
    JOIN Customer c ON o.Customer_ID = c.Customer_ID
    LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
    WHERE o.Order_ID = p_order_id;
    
    -- Order items
    SELECT 
        i.Item_ID,
        i.Item_Name,
        i.Category,
        oi.Quantity,
        i.Price AS Unit_Price,
        (oi.Quantity * i.Price) AS Subtotal
    FROM Order_Items oi
    JOIN Items i ON oi.Item_ID = i.Item_ID
    WHERE oi.Order_ID = p_order_id;
END//

-- ============================================
-- Procedure 7: Calculate Order Total
-- ============================================
CREATE PROCEDURE sp_Calculate_Order_Total(IN p_order_id INT)
BEGIN
    DECLARE total_amount DECIMAL(10,2);
    
    SELECT SUM(i.Price * oi.Quantity) INTO total_amount
    FROM Order_Items oi
    JOIN Items i ON oi.Item_ID = i.Item_ID
    WHERE oi.Order_ID = p_order_id;
    
    -- Update order
    UPDATE Orders
    SET Amount = COALESCE(total_amount, 0)
    WHERE Order_ID = p_order_id;
    
    SELECT p_order_id AS Order_ID, 
           COALESCE(total_amount, 0) AS Total_Amount;
END//

DELIMITER ;

SELECT 'Order management procedures created successfully' AS Status;
