-- ============================================
-- AUDIT TRAIL SYSTEM
-- Track all data changes for compliance
-- ============================================

USE restaurant_management;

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

DELIMITER //

-- Audit trigger for Orders
CREATE TRIGGER trg_audit_orders_insert AFTER INSERT ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (Table_Name, Record_ID, Action, New_Values)
    VALUES ('Orders', NEW.Order_ID, 'INSERT', JSON_OBJECT(
        'Order_ID', NEW.Order_ID, 'Amount', NEW.Amount, 'Customer_ID', NEW.Customer_ID,
        'Staff_ID', NEW.Staff_ID, 'Order_Type', NEW.Order_Type, 'Status', NEW.Status
    ));
END//

CREATE TRIGGER trg_audit_orders_update AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Old_Values, New_Values)
    VALUES ('Orders', NEW.Order_ID, 'UPDATE', 
        JSON_OBJECT('Amount', OLD.Amount, 'Status', OLD.Status),
        JSON_OBJECT('Amount', NEW.Amount, 'Status', NEW.Status)
    );
END//

CREATE TRIGGER trg_audit_orders_delete AFTER DELETE ON Orders
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Old_Values)
    VALUES ('Orders', OLD.Order_ID, 'DELETE', JSON_OBJECT(
        'Order_ID', OLD.Order_ID, 'Amount', OLD.Amount, 'Status', OLD.Status
    ));
END//

-- Audit trigger for Items
CREATE TRIGGER trg_audit_items_update AFTER UPDATE ON Items
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (Table_Name, Record_ID, Action, Old_Values, New_Values)
    VALUES ('Items', NEW.Item_ID, 'UPDATE',
        JSON_OBJECT('Price', OLD.Price, 'Available', OLD.Available),
        JSON_OBJECT('Price', NEW.Price, 'Available', NEW.Available)
    );
END//

DELIMITER ;

SELECT 'Audit trail system created successfully' AS Status;
