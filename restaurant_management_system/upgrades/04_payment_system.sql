-- ============================================
-- PAYMENT PROCESSING SYSTEM
-- Track payments and refunds
-- ============================================

USE restaurant_management;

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

DELIMITER //

CREATE PROCEDURE sp_Process_Payment(
    IN p_order_id INT,
    IN p_payment_method ENUM('Cash', 'Card', 'UPI', 'Wallet'),
    IN p_transaction_id VARCHAR(100),
    IN p_staff_id INT
)
BEGIN
    DECLARE v_order_amount DECIMAL(10,2);
    
    SELECT Amount INTO v_order_amount FROM Orders WHERE Order_ID = p_order_id;
    
    INSERT INTO Payments (Order_ID, Amount, Payment_Method, Transaction_ID, Payment_Status, Processed_By)
    VALUES (p_order_id, v_order_amount, p_payment_method, p_transaction_id, 'Completed', p_staff_id);
    
    UPDATE Orders SET Status = 'Completed' WHERE Order_ID = p_order_id;
    
    SELECT LAST_INSERT_ID() AS Payment_ID, 'Payment processed successfully' AS Message;
END//

CREATE PROCEDURE sp_Process_Refund(
    IN p_payment_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_reason TEXT,
    IN p_staff_id INT
)
BEGIN
    INSERT INTO Refunds (Payment_ID, Amount, Reason, Processed_By, Status)
    VALUES (p_payment_id, p_amount, p_reason, p_staff_id, 'Approved');
    
    UPDATE Payments SET Payment_Status = 'Refunded' WHERE Payment_ID = p_payment_id;
    
    SELECT LAST_INSERT_ID() AS Refund_ID, 'Refund processed successfully' AS Message;
END//

DELIMITER ;

CREATE VIEW vw_Payment_Summary AS
SELECT 
    DATE(p.Payment_Time) AS Payment_Date,
    p.Payment_Method,
    COUNT(*) AS Transaction_Count,
    SUM(p.Amount) AS Total_Amount,
    SUM(CASE WHEN p.Payment_Status = 'Completed' THEN p.Amount ELSE 0 END) AS Successful_Amount,
    SUM(CASE WHEN p.Payment_Status = 'Failed' THEN 1 ELSE 0 END) AS Failed_Count
FROM Payments p
GROUP BY DATE(p.Payment_Time), p.Payment_Method
ORDER BY Payment_Date DESC;

SELECT 'Payment processing system created successfully' AS Status;
