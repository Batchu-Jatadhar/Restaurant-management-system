-- ============================================
-- INVENTORY MANAGEMENT SYSTEM
-- Track ingredients and stock levels
-- ============================================

USE restaurant_management;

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

DELIMITER //

CREATE TRIGGER trg_reduce_stock_on_order AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Completed' AND OLD.Status != 'Completed' THEN
        UPDATE Ingredients i
        JOIN Recipe r ON i.Ingredient_ID = r.Ingredient_ID
        JOIN Order_Items oi ON r.Item_ID = oi.Item_ID
        SET i.Current_Stock = i.Current_Stock - (r.Quantity_Required * oi.Quantity)
        WHERE oi.Order_ID = NEW.Order_ID;
    END IF;
END//

CREATE TRIGGER trg_check_stock_level AFTER UPDATE ON Ingredients
FOR EACH ROW
BEGIN
    IF NEW.Current_Stock < NEW.Min_Stock_Level AND OLD.Current_Stock >= OLD.Min_Stock_Level THEN
        INSERT INTO Stock_Alerts (Ingredient_ID, Alert_Type)
        VALUES (NEW.Ingredient_ID, 'Low Stock');
    END IF;
    
    IF NEW.Current_Stock <= 0 AND OLD.Current_Stock > 0 THEN
        INSERT INTO Stock_Alerts (Ingredient_ID, Alert_Type)
        VALUES (NEW.Ingredient_ID, 'Out of Stock');
        
        UPDATE Items SET Available = FALSE
        WHERE Item_ID IN (
            SELECT Item_ID FROM Recipe WHERE Ingredient_ID = NEW.Ingredient_ID
        );
    END IF;
END//

CREATE PROCEDURE sp_Restock_Ingredient(
    IN p_ingredient_id INT,
    IN p_quantity DECIMAL(10,2)
)
BEGIN
    UPDATE Ingredients
    SET Current_Stock = Current_Stock + p_quantity,
        Last_Restocked = NOW()
    WHERE Ingredient_ID = p_ingredient_id;
    
    UPDATE Stock_Alerts SET Resolved = TRUE
    WHERE Ingredient_ID = p_ingredient_id AND Resolved = FALSE;
    
    SELECT CONCAT('Restocked ', p_quantity, ' units') AS Message;
END//

CREATE PROCEDURE sp_Check_Item_Availability(IN p_item_id INT)
BEGIN
    SELECT 
        i.Item_ID,
        i.Item_Name,
        ing.Name AS Ingredient,
        r.Quantity_Required,
        ing.Current_Stock,
        CASE 
            WHEN ing.Current_Stock >= r.Quantity_Required THEN 'Available'
            ELSE 'Insufficient Stock'
        END AS Status
    FROM Items i
    JOIN Recipe r ON i.Item_ID = r.Item_ID
    JOIN Ingredients ing ON r.Ingredient_ID = ing.Ingredient_ID
    WHERE i.Item_ID = p_item_id;
END//

DELIMITER ;

CREATE VIEW vw_Low_Stock_Alerts AS
SELECT 
    i.Ingredient_ID,
    i.Name AS Ingredient_Name,
    i.Current_Stock,
    i.Min_Stock_Level,
    i.Unit,
    i.Supplier,
    (i.Min_Stock_Level - i.Current_Stock) AS Reorder_Quantity
FROM Ingredients i
WHERE i.Current_Stock < i.Min_Stock_Level
ORDER BY i.Current_Stock ASC;

SELECT 'Inventory management system created successfully' AS Status;
