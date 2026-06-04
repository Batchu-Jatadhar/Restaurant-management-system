-- ============================================
-- SECURITY ENHANCEMENTS
-- Session management and access control
-- ============================================

USE restaurant_management;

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

INSERT INTO Roles (Role_Name, Permissions) VALUES
('Manager', '{"orders": "all", "staff": "all", "reports": "all", "items": "all"}'),
('Waiter', '{"orders": "create,read,update", "tables": "read,update"}'),
('Chef', '{"orders": "read", "items": "read", "kitchen": "all"}'),
('Cashier', '{"orders": "read", "payments": "all", "reports": "read"}');

DELIMITER //

CREATE PROCEDURE sp_Create_Session(
    IN p_user_type ENUM('Customer', 'Staff', 'Admin'),
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45)
)
BEGIN
    DECLARE v_session_id VARCHAR(64);
    SET v_session_id = SHA2(CONCAT(p_user_type, p_user_id, NOW(), RAND()), 256);
    
    INSERT INTO User_Sessions (Session_ID, User_Type, User_ID, IP_Address, Expires_At)
    VALUES (v_session_id, p_user_type, p_user_id, p_ip_address, DATE_ADD(NOW(), INTERVAL 24 HOUR));
    
    SELECT v_session_id AS Session_ID;
END//

CREATE PROCEDURE sp_Validate_Session(IN p_session_id VARCHAR(64))
BEGIN
    DECLARE v_valid BOOLEAN;
    
    SELECT COUNT(*) > 0 INTO v_valid
    FROM User_Sessions
    WHERE Session_ID = p_session_id AND Expires_At > NOW();
    
    IF v_valid THEN
        UPDATE User_Sessions SET Last_Activity = NOW() WHERE Session_ID = p_session_id;
        SELECT TRUE AS Valid, User_Type, User_ID FROM User_Sessions WHERE Session_ID = p_session_id;
    ELSE
        SELECT FALSE AS Valid;
    END IF;
END//

CREATE PROCEDURE sp_Register_Customer(
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(15),
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(255)
)
BEGIN
    DECLARE v_hashed_password VARCHAR(255);
    SET v_hashed_password = SHA2(p_password, 256);
    
    INSERT INTO Customer (Name, Phone, Email, Password)
    VALUES (p_name, p_phone, p_email, v_hashed_password);
    
    SELECT LAST_INSERT_ID() AS Customer_ID, 'Registration successful' AS Message;
END//

DELIMITER ;

SELECT 'Security enhancements created successfully' AS Status;
