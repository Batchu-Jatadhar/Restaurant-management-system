-- ============================================
-- USEFUL QUERIES
-- Common queries for restaurant operations
-- ============================================

USE restaurant_management;

-- ============================================
-- CUSTOMER QUERIES
-- ============================================

-- Query 1: Get all customers with their spending
SELECT 
    c.Customer_ID,
    c.Name,
    c.Email,
    c.Phone,
    COUNT(o.Order_ID) AS Total_Orders,
    COALESCE(SUM(o.Amount), 0) AS Total_Spent
FROM Customer c
LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID AND o.Status = 'Completed'
GROUP BY c.Customer_ID, c.Name, c.Email, c.Phone
ORDER BY Total_Spent DESC;

-- Query 2: Get customer order details with items
SELECT 
    o.Order_ID,
    c.Name AS Customer,
    GROUP_CONCAT(CONCAT(i.Item_Name, ' (', oi.Quantity, ')') SEPARATOR ', ') AS Items,
    o.Amount AS Total,
    o.Status,
    s.Name AS Staff
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
LEFT JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
LEFT JOIN Items i ON oi.Item_ID = i.Item_ID
WHERE DATE(o.Time) = CURDATE()
GROUP BY o.Order_ID, c.Name, o.Amount, o.Status, s.Name
ORDER BY o.Time DESC;

-- ============================================
-- ORDER QUERIES
-- ============================================

-- Query 3: Get pending orders
SELECT 
    o.Order_ID,
    c.Name AS Customer,
    c.Phone,
    o.Order_Type,
    o.Amount,
    o.Status,
    s.Name AS Assigned_Staff,
    TIMESTAMPDIFF(MINUTE, o.Time, NOW()) AS Minutes_Waiting
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
WHERE o.Status IN ('Pending', 'Preparing')
ORDER BY o.Time;

-- Query 4: Get order details by ID
SELECT 
    o.Order_ID,
    o.Time,
    c.Name AS Customer,
    c.Phone AS Customer_Phone,
    s.Name AS Staff,
    o.Order_Type,
    o.Status,
    o.Amount
FROM Orders o
JOIN Customer c ON o.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON o.Staff_ID = s.Staff_ID
WHERE o.Order_ID = 1; -- Change order ID as needed

-- Query 5: Get items in an order
SELECT 
    i.Item_Name,
    oi.Quantity,
    i.Price AS Unit_Price,
    (oi.Quantity * i.Price) AS Subtotal
FROM Order_Items oi
JOIN Items i ON oi.Item_ID = i.Item_ID
WHERE oi.Order_ID = 1; -- Change order ID as needed

-- ============================================
-- MENU/ITEM QUERIES
-- ============================================

-- Query 6: Get full menu
SELECT 
    Item_ID,
    Item_Name,
    Category,
    Price,
    CASE WHEN Available = 1 THEN 'Yes' ELSE 'No' END AS Available
FROM Items
ORDER BY Category, Item_Name;

-- Query 7: Most popular items
SELECT 
    i.Item_Name,
    i.Category,
    COUNT(oi.Order_ID) AS Times_Ordered,
    SUM(oi.Quantity) AS Total_Quantity_Sold,
    SUM(oi.Quantity * i.Price) AS Revenue_Generated
FROM Items i
JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
GROUP BY i.Item_ID, i.Item_Name, i.Category
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- Query 8: Items by category with sales
SELECT 
    i.Category,
    i.Item_Name,
    i.Price,
    COALESCE(SUM(oi.Quantity), 0) AS Units_Sold,
    COALESCE(SUM(oi.Quantity * i.Price), 0) AS Revenue
FROM Items i
LEFT JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
GROUP BY i.Category, i.Item_Name, i.Price
ORDER BY i.Category, Revenue DESC;

-- ============================================
-- STAFF QUERIES
-- ============================================

-- Query 9: Staff performance
SELECT 
    s.Name,
    s.Rating,
    COUNT(DISTINCT sio.Order_ID) AS Orders_Handled,
    SUM(o.Amount) AS Revenue_Generated,
    AVG(f.Staff_Rating) AS Avg_Feedback_Rating
FROM Staff s
LEFT JOIN Staff_Interacts_Order sio ON s.Staff_ID = sio.Staff_ID
LEFT JOIN Orders o ON sio.Order_ID = o.Order_ID AND o.Status = 'Completed'
LEFT JOIN Feedback f ON s.Staff_ID = f.Staff_ID
WHERE s.Active = TRUE
GROUP BY s.Staff_ID, s.Name, s.Rating
ORDER BY Revenue_Generated DESC;

-- Query 10: Staff workload today
SELECT 
    s.Name,
    COUNT(sio.Order_ID) AS Orders_Today,
    SUM(o.Amount) AS Revenue_Today
FROM Staff s
LEFT JOIN Staff_Interacts_Order sio ON s.Staff_ID = sio.Staff_ID
LEFT JOIN Orders o ON sio.Order_ID = o.Order_ID
WHERE DATE(o.Time) = CURDATE()
GROUP BY s.Staff_ID, s.Name
ORDER BY Orders_Today DESC;

-- ============================================
-- TABLE QUERIES
-- ============================================

-- Query 11: Table availability
SELECT 
    Table_Number,
    Total_People AS Capacity,
    CASE 
        WHEN Customer_ID IS NOT NULL THEN 'Occupied'
        ELSE 'Available'
    END AS Status,
    Time AS Occupied_Since
FROM Dining_Tables
ORDER BY Table_Number;

-- Query 12: Table utilization
SELECT 
    dt.Table_Number,
    dt.Total_People AS Capacity,
    COUNT(DISTINCT tho.Order_ID) AS Times_Used,
    SUM(o.Amount) AS Revenue_Generated
FROM Dining_Tables dt
LEFT JOIN Table_Has_Order tho ON dt.Table_Number = tho.Table_Number
LEFT JOIN Orders o ON tho.Order_ID = o.Order_ID AND o.Status = 'Completed'
GROUP BY dt.Table_Number, dt.Total_People
ORDER BY Revenue_Generated DESC;

-- ============================================
-- REVENUE QUERIES
-- ============================================

-- Query 13: Today's revenue
SELECT 
    COUNT(Order_ID) AS Total_Orders,
    SUM(CASE WHEN Order_Type = 'Dine-in' THEN 1 ELSE 0 END) AS Dine_In,
    SUM(CASE WHEN Order_Type = 'Parcel' THEN 1 ELSE 0 END) AS Parcel,
    SUM(Amount) AS Total_Revenue,
    AVG(Amount) AS Avg_Order_Value
FROM Orders
WHERE DATE(Time) = CURDATE()
AND Status = 'Completed';

-- Query 14: Revenue by date range
SELECT 
    DATE(Time) AS Date,
    COUNT(Order_ID) AS Orders,
    SUM(Amount) AS Revenue
FROM Orders
WHERE DATE(Time) BETWEEN '2026-02-01' AND '2026-02-09'
AND Status = 'Completed'
GROUP BY DATE(Time)
ORDER BY Date;

-- Query 15: Revenue by order type
SELECT 
    Order_Type,
    COUNT(Order_ID) AS Orders,
    SUM(Amount) AS Revenue,
    AVG(Amount) AS Avg_Order_Value
FROM Orders
WHERE Status = 'Completed'
GROUP BY Order_Type;

-- ============================================
-- FEEDBACK QUERIES
-- ============================================

-- Query 16: Recent feedback
SELECT 
    f.Feedback_Date,
    c.Name AS Customer,
    s.Name AS Staff,
    i.Item_Name,
    f.Staff_Rating,
    f.Item_Rating,
    f.Comments
FROM Feedback f
JOIN Customer c ON f.Customer_ID = c.Customer_ID
LEFT JOIN Staff s ON f.Staff_ID = s.Staff_ID
LEFT JOIN Items i ON f.Item_ID = i.Item_ID
ORDER BY f.Feedback_Date DESC
LIMIT 20;

-- Query 17: Average ratings
SELECT 
    'Staff' AS Rating_Type,
    ROUND(AVG(Staff_Rating), 2) AS Average_Rating,
    COUNT(*) AS Total_Ratings
FROM Feedback
WHERE Staff_Rating IS NOT NULL

UNION ALL

SELECT 
    'Items' AS Rating_Type,
    ROUND(AVG(Item_Rating), 2) AS Average_Rating,
    COUNT(*) AS Total_Ratings
FROM Feedback
WHERE Item_Rating IS NOT NULL;

-- ============================================
-- BOOKING QUERIES
-- ============================================

-- Query 18: Today's bookings
SELECT 
    bf.Table_Number,
    c.Name AS Customer,
    c.Phone,
    bf.Booking_Time,
    bf.Number_Of_People,
    dt.Total_People AS Table_Capacity
FROM Books_For bf
JOIN Customer c ON bf.Customer_ID = c.Customer_ID
JOIN Dining_Tables dt ON bf.Table_Number = dt.Table_Number
WHERE DATE(bf.Booking_Time) = CURDATE()
ORDER BY bf.Booking_Time;

-- Query 19: Upcoming bookings
SELECT 
    bf.Table_Number,
    c.Name AS Customer,
    c.Phone,
    bf.Booking_Time,
    bf.Number_Of_People
FROM Books_For bf
JOIN Customer c ON bf.Customer_ID = c.Customer_ID
WHERE bf.Booking_Time > NOW()
ORDER BY bf.Booking_Time
LIMIT 20;

-- ============================================
-- ANALYTICS QUERIES
-- ============================================

-- Query 20: Peak hours
SELECT 
    HOUR(Time) AS Hour,
    COUNT(Order_ID) AS Orders,
    SUM(Amount) AS Revenue
FROM Orders
WHERE DATE(Time) = CURDATE()
AND Status = 'Completed'
GROUP BY HOUR(Time)
ORDER BY Orders DESC;

-- Query 21: Category performance
SELECT 
    i.Category,
    COUNT(DISTINCT i.Item_ID) AS Items,
    SUM(oi.Quantity) AS Units_Sold,
    SUM(oi.Quantity * i.Price) AS Revenue
FROM Items i
LEFT JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
GROUP BY i.Category
ORDER BY Revenue DESC;

-- Query 22: Customer retention
SELECT 
    CASE 
        WHEN order_count = 1 THEN 'One-time'
        WHEN order_count BETWEEN 2 AND 5 THEN 'Occasional'
        WHEN order_count BETWEEN 6 AND 10 THEN 'Regular'
        ELSE 'Loyal'
    END AS Customer_Type,
    COUNT(*) AS Number_of_Customers
FROM (
    SELECT Customer_ID, COUNT(Order_ID) AS order_count
    FROM Orders
    WHERE Status = 'Completed'
    GROUP BY Customer_ID
) AS customer_orders
GROUP BY Customer_Type;

SELECT '=== Query Reference Guide Complete ===' AS Status;
