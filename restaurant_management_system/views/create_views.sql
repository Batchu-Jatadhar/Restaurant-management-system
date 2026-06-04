-- ============================================
-- VIEWS
-- Pre-defined views for common queries
-- ============================================

USE restaurant_management;

-- ============================================
-- View 1: Customer Order History
-- ============================================
CREATE VIEW vw_Customer_Order_Details AS
SELECT 
    c.Customer_ID,
    c.Name AS Customer_Name,
    c.Email,
    c.Phone,
    o.Order_ID,
    o.Amount,
    o.Time AS Order_Time,
    o.Order_Type,
    o.Status,
    s.Name AS Served_By_Staff
FROM Customer c
JOIN Orders o ON c.Customer_ID = o.Customer_ID
LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
ORDER BY o.Time DESC;

-- ============================================
-- View 2: Menu with Details
-- ============================================
CREATE VIEW vw_Menu AS
SELECT 
    Item_ID,
    Item_Name,
    Category,
    CONCAT('$', FORMAT(Price, 2)) AS Price_Formatted,
    Price,
    CASE WHEN Available = 1 THEN 'Available' ELSE 'Not Available' END AS Availability_Status,
    Available
FROM Items
ORDER BY Category, Item_Name;

-- ============================================
-- View 3: Staff Performance Summary
-- ============================================
CREATE VIEW vw_Staff_Performance AS
SELECT 
    s.Staff_ID,
    s.Name AS Staff_Name,
    s.Phone,
    s.Email,
    s.Rating AS Overall_Rating,
    s.Hire_Date,
    COUNT(DISTINCT sio.Order_ID) AS Total_Orders_Handled,
    SUM(o.Amount) AS Total_Revenue_Generated,
    AVG(f.Staff_Rating) AS Avg_Feedback_Rating,
    COUNT(DISTINCT f.Feedback_ID) AS Total_Feedback_Received
FROM Staff s
LEFT JOIN Staff_Interacts_Order sio ON s.Staff_ID = sio.Staff_ID
LEFT JOIN Orders o ON sio.Order_ID = o.Order_ID AND o.Status = 'Completed'
LEFT JOIN Feedback f ON s.Staff_ID = f.Staff_ID
GROUP BY s.Staff_ID, s.Name, s.Phone, s.Email, s.Rating, s.Hire_Date
ORDER BY Total_Revenue_Generated DESC;

-- ============================================
-- View 4: Table Status Overview
-- ============================================
CREATE VIEW vw_Table_Status AS
SELECT 
    dt.Table_Number,
    dt.Total_People AS Capacity,
    CASE 
        WHEN dt.Customer_ID IS NOT NULL THEN 'Occupied'
        ELSE 'Available'
    END AS Status,
    c.Name AS Current_Customer,
    dt.Time AS Occupied_Since,
    TIMESTAMPDIFF(MINUTE, dt.Time, NOW()) AS Minutes_Occupied,
    o.Order_ID,
    o.Status AS Order_Status
FROM Dining_Tables dt
LEFT JOIN Customer c ON dt.Customer_ID = c.Customer_ID
LEFT JOIN Orders o ON dt.Order_ID = o.Order_ID;

-- ============================================
-- View 5: Daily Sales Summary
-- ============================================
CREATE VIEW vw_Daily_Sales AS
SELECT 
    DATE(Time) AS Sale_Date,
    COUNT(Order_ID) AS Total_Orders,
    SUM(CASE WHEN Order_Type = 'Dine-in' THEN 1 ELSE 0 END) AS Dine_In_Orders,
    SUM(CASE WHEN Order_Type = 'Parcel' THEN 1 ELSE 0 END) AS Parcel_Orders,
    SUM(Amount) AS Total_Revenue,
    AVG(Amount) AS Average_Order_Value,
    MAX(Amount) AS Highest_Order,
    MIN(Amount) AS Lowest_Order
FROM Orders
WHERE Status = 'Completed'
GROUP BY DATE(Time)
ORDER BY Sale_Date DESC;

-- ============================================
-- View 6: Popular Items Report
-- ============================================
CREATE VIEW vw_Popular_Items AS
SELECT 
    i.Item_ID,
    i.Item_Name,
    i.Category,
    i.Price,
    COUNT(oi.Order_ID) AS Times_Ordered,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    SUM(oi.Quantity * i.Price) AS Total_Revenue,
    AVG(f.Item_Rating) AS Avg_Item_Rating,
    i.Available
FROM Items i
LEFT JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
LEFT JOIN Feedback f ON i.Item_ID = f.Item_ID
GROUP BY i.Item_ID, i.Item_Name, i.Category, i.Price, i.Available
ORDER BY Total_Quantity_Sold DESC;

-- ============================================
-- View 7: Customer Loyalty Report
-- ============================================
CREATE VIEW vw_Customer_Loyalty AS
SELECT 
    c.Customer_ID,
    c.Name,
    c.Email,
    c.Phone,
    COUNT(o.Order_ID) AS Total_Orders,
    SUM(o.Amount) AS Total_Spent,
    AVG(o.Amount) AS Avg_Order_Value,
    MAX(o.Time) AS Last_Order_Date,
    DATEDIFF(CURDATE(), MAX(DATE(o.Time))) AS Days_Since_Last_Order,
    CASE 
        WHEN COUNT(o.Order_ID) >= 20 THEN 'VIP'
        WHEN COUNT(o.Order_ID) >= 10 THEN 'Gold'
        WHEN COUNT(o.Order_ID) >= 5 THEN 'Silver'
        ELSE 'Regular'
    END AS Loyalty_Tier
FROM Customer c
LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID AND o.Status = 'Completed'
GROUP BY c.Customer_ID, c.Name, c.Email, c.Phone
ORDER BY Total_Spent DESC;

-- ============================================
-- View 8: Feedback Summary
-- ============================================
CREATE VIEW vw_Feedback_Summary AS
SELECT 
    f.Feedback_ID,
    c.Name AS Customer_Name,
    s.Name AS Staff_Name,
    i.Item_Name,
    f.Staff_Rating,
    f.Item_Rating,
    f.Comments,
    f.Feedback_Date,
    o.Order_ID
FROM Feedback f
JOIN Customer c ON f.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON f.Staff_ID = s.Staff_ID
LEFT JOIN Items i ON f.Item_ID = i.Item_ID
LEFT JOIN Orders o ON f.Order_ID = o.Order_ID
ORDER BY f.Feedback_Date DESC;

-- ============================================
-- View 9: Active Orders
-- ============================================
CREATE VIEW vw_Active_Orders AS
SELECT 
    o.Order_ID,
    c.Name AS Customer_Name,
    c.Phone AS Customer_Phone,
    s.Name AS Staff_Name,
    o.Order_Type,
    o.Status,
    o.Amount,
    o.Time AS Order_Time,
    TIMESTAMPDIFF(MINUTE, o.Time, NOW()) AS Minutes_Since_Order,
    GROUP_CONCAT(CONCAT(i.Item_Name, ' (', oi.Quantity, ')') SEPARATOR ', ') AS Items
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
LEFT JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
LEFT JOIN Items i ON oi.Item_ID = i.Item_ID
WHERE o.Status NOT IN ('Completed')
GROUP BY o.Order_ID, c.Name, c.Phone, s.Name, o.Order_Type, o.Status, o.Amount, o.Time
ORDER BY o.Time;

-- ============================================
-- View 10: Today's Overview
-- ============================================
CREATE VIEW vw_Today_Overview AS
SELECT 
    (SELECT COUNT(*) FROM Orders WHERE DATE(Time) = CURDATE()) AS Total_Orders_Today,
    (SELECT COUNT(*) FROM Orders WHERE DATE(Time) = CURDATE() AND Status = 'Completed') AS Completed_Orders,
    (SELECT COUNT(*) FROM Orders WHERE DATE(Time) = CURDATE() AND Status IN ('Pending', 'Preparing')) AS Pending_Orders,
    (SELECT SUM(Amount) FROM Orders WHERE DATE(Time) = CURDATE() AND Status = 'Completed') AS Today_Revenue,
    (SELECT COUNT(DISTINCT Customer_ID) FROM Orders WHERE DATE(Time) = CURDATE()) AS Unique_Customers_Today,
    (SELECT COUNT(*) FROM Dining_Tables WHERE Customer_ID IS NOT NULL) AS Occupied_Tables,
    (SELECT COUNT(*) FROM Dining_Tables WHERE Customer_ID IS NULL) AS Available_Tables;

-- ============================================
-- View 11: Category Performance
-- ============================================
CREATE VIEW vw_Category_Performance AS
SELECT 
    i.Category,
    COUNT(DISTINCT i.Item_ID) AS Items_In_Category,
    SUM(oi.Quantity) AS Total_Units_Sold,
    SUM(oi.Quantity * i.Price) AS Total_Revenue,
    AVG(i.Price) AS Avg_Item_Price,
    AVG(f.Item_Rating) AS Avg_Category_Rating
FROM Items i
LEFT JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
LEFT JOIN Feedback f ON i.Item_ID = f.Item_ID
GROUP BY i.Category
ORDER BY Total_Revenue DESC;

-- ============================================
-- View 12: Parcel Orders Summary
-- ============================================
CREATE VIEW vw_Parcel_Orders AS
SELECT 
    p.Order_ID,
    c.Name AS Customer_Name,
    c.Phone AS Customer_Phone,
    s.Name AS Staff_Processing,
    p.Amount,
    p.Time,
    o.Status,
    TIMESTAMPDIFF(MINUTE, p.Time, NOW()) AS Minutes_Since_Order
FROM Parcel p
JOIN Customer c ON p.Customer_ID = c.Customer_ID
JOIN Orders o ON p.Order_ID = o.Order_ID
LEFT JOIN Staff s ON p.Staff_ID = s.Staff_ID
ORDER BY p.Time DESC;

SELECT 'Views created successfully' AS Status;
