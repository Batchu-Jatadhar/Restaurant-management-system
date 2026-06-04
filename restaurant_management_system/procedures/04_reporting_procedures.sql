-- ============================================
-- STORED PROCEDURES - REPORTING & ANALYTICS
-- Procedures for business intelligence and reports
-- ============================================

USE restaurant_management;

DELIMITER //

-- ============================================
-- Procedure 1: Daily Revenue Report
-- ============================================
CREATE PROCEDURE sp_Daily_Revenue(IN p_date DATE)
BEGIN
    SELECT 
        DATE(Time) AS Date,
        COUNT(Order_ID) AS Total_Orders,
        SUM(CASE WHEN Order_Type = 'Dine-in' THEN 1 ELSE 0 END) AS Dine_In_Orders,
        SUM(CASE WHEN Order_Type = 'Parcel' THEN 1 ELSE 0 END) AS Parcel_Orders,
        SUM(Amount) AS Total_Revenue,
        AVG(Amount) AS Average_Order_Value,
        MAX(Amount) AS Highest_Order,
        MIN(Amount) AS Lowest_Order
    FROM Orders
    WHERE DATE(Time) = p_date
    AND Status = 'Completed'
    GROUP BY DATE(Time);
END//

-- ============================================
-- Procedure 2: Monthly Revenue Report
-- ============================================
CREATE PROCEDURE sp_Monthly_Revenue(
    IN p_year INT,
    IN p_month INT
)
BEGIN
    SELECT 
        DATE_FORMAT(Time, '%Y-%m') AS Month,
        COUNT(Order_ID) AS Total_Orders,
        SUM(Amount) AS Total_Revenue,
        AVG(Amount) AS Average_Order_Value,
        SUM(CASE WHEN Order_Type = 'Dine-in' THEN Amount ELSE 0 END) AS Dine_In_Revenue,
        SUM(CASE WHEN Order_Type = 'Parcel' THEN Amount ELSE 0 END) AS Parcel_Revenue
    FROM Orders
    WHERE YEAR(Time) = p_year
    AND MONTH(Time) = p_month
    AND Status = 'Completed'
    GROUP BY DATE_FORMAT(Time, '%Y-%m');
END//

-- ============================================
-- Procedure 3: Top Selling Items
-- ============================================
CREATE PROCEDURE sp_Top_Selling_Items(IN p_limit INT)
BEGIN
    SELECT 
        i.Item_ID,
        i.Item_Name,
        i.Category,
        i.Price,
        COUNT(oi.Order_ID) AS Times_Ordered,
        SUM(oi.Quantity) AS Total_Quantity_Sold,
        SUM(oi.Quantity * i.Price) AS Total_Revenue,
        AVG(f.Item_Rating) AS Avg_Rating
    FROM Items i
    JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
    LEFT JOIN Feedback f ON i.Item_ID = f.Item_ID
    GROUP BY i.Item_ID, i.Item_Name, i.Category, i.Price
    ORDER BY Total_Quantity_Sold DESC
    LIMIT p_limit;
END//

-- ============================================
-- Procedure 4: Least Selling Items
-- ============================================
CREATE PROCEDURE sp_Least_Selling_Items(IN p_limit INT)
BEGIN
    SELECT 
        i.Item_ID,
        i.Item_Name,
        i.Category,
        i.Price,
        COALESCE(SUM(oi.Quantity), 0) AS Total_Quantity_Sold,
        i.Available
    FROM Items i
    LEFT JOIN Order_Items oi ON i.Item_ID = oi.Item_ID
    GROUP BY i.Item_ID, i.Item_Name, i.Category, i.Price, i.Available
    ORDER BY Total_Quantity_Sold ASC
    LIMIT p_limit;
END//

-- ============================================
-- Procedure 5: Customer Loyalty Report (Top Customers)
-- ============================================
CREATE PROCEDURE sp_Top_Customers(IN p_limit INT)
BEGIN
    SELECT 
        c.Customer_ID,
        c.Name,
        c.Email,
        c.Phone,
        COUNT(o.Order_ID) AS Total_Orders,
        SUM(o.Amount) AS Total_Spent,
        AVG(o.Amount) AS Avg_Order_Value,
        MAX(o.Time) AS Last_Order_Date,
        DATEDIFF(CURDATE(), MAX(DATE(o.Time))) AS Days_Since_Last_Order
    FROM Customer c
    LEFT JOIN Orders o ON c.Customer_ID = o.Customer_ID
    WHERE o.Status = 'Completed'
    GROUP BY c.Customer_ID, c.Name, c.Email, c.Phone
    ORDER BY Total_Spent DESC
    LIMIT p_limit;
END//

-- ============================================
-- Procedure 6: Staff Performance Ranking
-- ============================================
CREATE PROCEDURE sp_Staff_Performance_Ranking()
BEGIN
    SELECT 
        s.Staff_ID,
        s.Name,
        s.Rating AS Overall_Rating,
        COUNT(DISTINCT sio.Order_ID) AS Orders_Handled,
        SUM(o.Amount) AS Revenue_Generated,
        AVG(f.Staff_Rating) AS Avg_Feedback_Rating,
        COUNT(DISTINCT f.Feedback_ID) AS Total_Feedbacks,
        RANK() OVER (ORDER BY SUM(o.Amount) DESC) AS Revenue_Rank,
        RANK() OVER (ORDER BY AVG(f.Staff_Rating) DESC) AS Rating_Rank
    FROM Staff s
    LEFT JOIN Staff_Interacts_Order sio ON s.Staff_ID = sio.Staff_ID
    LEFT JOIN Orders o ON sio.Order_ID = o.Order_ID AND o.Status = 'Completed'
    LEFT JOIN Feedback f ON s.Staff_ID = f.Staff_ID
    WHERE s.Active = TRUE
    GROUP BY s.Staff_ID, s.Name, s.Rating
    ORDER BY Revenue_Generated DESC;
END//

-- ============================================
-- Procedure 7: Peak Hours Analysis
-- ============================================
CREATE PROCEDURE sp_Peak_Hours_Analysis(IN p_date DATE)
BEGIN
    SELECT 
        HOUR(Time) AS Hour_Of_Day,
        COUNT(Order_ID) AS Number_Of_Orders,
        SUM(Amount) AS Revenue,
        AVG(Amount) AS Avg_Order_Value
    FROM Orders
    WHERE DATE(Time) = p_date
    AND Status = 'Completed'
    GROUP BY HOUR(Time)
    ORDER BY Number_Of_Orders DESC;
END//

-- ============================================
-- Procedure 8: Category-wise Sales
-- ============================================
CREATE PROCEDURE sp_Category_Sales_Report()
BEGIN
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
END//

-- ============================================
-- Procedure 9: Table Utilization Report
-- ============================================
CREATE PROCEDURE sp_Table_Utilization_Report()
BEGIN
    SELECT 
        dt.Table_Number,
        dt.Total_People AS Capacity,
        COUNT(DISTINCT tho.Order_ID) AS Times_Used,
        SUM(o.Amount) AS Revenue_Generated,
        AVG(o.Amount) AS Avg_Order_Value,
        COUNT(DISTINCT bf.Customer_ID) AS Total_Bookings
    FROM Dining_Tables dt
    LEFT JOIN Table_Has_Order tho ON dt.Table_Number = tho.Table_Number
    LEFT JOIN Orders o ON tho.Order_ID = o.Order_ID AND o.Status = 'Completed'
    LEFT JOIN Books_For bf ON dt.Table_Number = bf.Table_Number
    GROUP BY dt.Table_Number, dt.Total_People
    ORDER BY Revenue_Generated DESC;
END//

-- ============================================
-- Procedure 10: Feedback Summary Report
-- ============================================
CREATE PROCEDURE sp_Feedback_Summary_Report()
BEGIN
    SELECT 
        COUNT(Feedback_ID) AS Total_Feedbacks,
        AVG(Staff_Rating) AS Avg_Staff_Rating,
        AVG(Item_Rating) AS Avg_Item_Rating,
        SUM(CASE WHEN Staff_Rating >= 4 THEN 1 ELSE 0 END) AS Positive_Staff_Ratings,
        SUM(CASE WHEN Staff_Rating < 3 THEN 1 ELSE 0 END) AS Negative_Staff_Ratings,
        SUM(CASE WHEN Item_Rating >= 4 THEN 1 ELSE 0 END) AS Positive_Item_Ratings,
        SUM(CASE WHEN Item_Rating < 3 THEN 1 ELSE 0 END) AS Negative_Item_Ratings
    FROM Feedback
    WHERE Feedback_Date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);
END//

-- ============================================
-- Procedure 11: Order Status Distribution
-- ============================================
CREATE PROCEDURE sp_Order_Status_Distribution()
BEGIN
    SELECT 
        Status,
        COUNT(Order_ID) AS Order_Count,
        SUM(Amount) AS Total_Amount,
        ROUND((COUNT(Order_ID) * 100.0 / (SELECT COUNT(*) FROM Orders)), 2) AS Percentage
    FROM Orders
    WHERE DATE(Time) = CURDATE()
    GROUP BY Status
    ORDER BY Order_Count DESC;
END//

-- ============================================
-- Procedure 12: Revenue Comparison (Today vs Yesterday)
-- ============================================
CREATE PROCEDURE sp_Revenue_Comparison()
BEGIN
    SELECT 
        'Today' AS Period,
        COUNT(Order_ID) AS Orders,
        SUM(Amount) AS Revenue
    FROM Orders
    WHERE DATE(Time) = CURDATE()
    AND Status = 'Completed'
    
    UNION ALL
    
    SELECT 
        'Yesterday' AS Period,
        COUNT(Order_ID) AS Orders,
        SUM(Amount) AS Revenue
    FROM Orders
    WHERE DATE(Time) = DATE_SUB(CURDATE(), INTERVAL 1 DAY)
    AND Status = 'Completed';
END//

DELIMITER ;

SELECT 'Reporting and analytics procedures created successfully' AS Status;
