# Quick Start Guide - Restaurant Management System

## 🚀 Getting Started in 5 Minutes

### Installation

**Option 1: Automatic Installation (Recommended)**
```bash
cd restaurant_management_system
mysql -u root -p < INSTALL.sql
```

**Option 2: Step-by-Step Installation**
```bash
mysql -u root -p < database/01_create_database.sql
mysql -u root -p < database/02_create_entity_tables.sql
mysql -u root -p < database/03_create_relationship_tables.sql
mysql -u root -p < triggers/create_triggers.sql
mysql -u root -p < procedures/01_order_procedures.sql
mysql -u root -p < procedures/02_table_procedures.sql
mysql -u root -p < procedures/03_customer_staff_procedures.sql
mysql -u root -p < procedures/04_reporting_procedures.sql
mysql -u root -p < views/create_views.sql
mysql -u root -p < sample_data/insert_sample_data.sql
```

### First Steps

1. **Connect to Database**
```sql
USE restaurant_management;
```

2. **View Sample Data**
```sql
-- See all customers
SELECT * FROM Customer LIMIT 5;

-- See all menu items
SELECT * FROM vw_Menu;

-- See today's orders
SELECT * FROM vw_Active_Orders;
```

## 📖 Common Tasks

### 1. Taking a New Order

```sql
-- Step 1: Create the order
CALL sp_Place_Order(
    1,           -- Customer ID
    1,           -- Staff ID
    'Dine-in'    -- Order Type: 'Dine-in' or 'Parcel'
);
-- Note the New_Order_ID returned (e.g., 11)

-- Step 2: Add items to the order
CALL sp_Add_Item_To_Order(11, 1, 2);   -- 2 Pizzas
CALL sp_Add_Item_To_Order(11, 9, 1);   -- 1 Caesar Salad
CALL sp_Add_Item_To_Order(11, 23, 2);  -- 2 Iced Teas

-- Step 3: View order details
CALL sp_Get_Order_Details(11);

-- Step 4: Update order status as it progresses
CALL sp_Update_Order_Status(11, 'Preparing');
CALL sp_Update_Order_Status(11, 'Ready');
CALL sp_Update_Order_Status(11, 'Served');
CALL sp_Update_Order_Status(11, 'Completed');
```

### 2. Managing Table Reservations

```sql
-- Check available tables for 4 people
CALL sp_Get_Available_Tables(4);

-- Book a table
CALL sp_Book_Table(
    1,                           -- Customer ID
    3,                           -- Table Number
    '2026-02-10 19:00:00',      -- Booking Time
    4                            -- Number of People
);

-- Check in customer when they arrive
CALL sp_Check_In_Table(1, 3);

-- Assign order to table
CALL sp_Assign_Order_To_Table(3, 11);

-- Clear table when done
CALL sp_Clear_Table(3);
```

### 3. Customer Management

```sql
-- Register new customer
CALL sp_Register_Customer(
    'John Smith',
    '5551234567',
    'john.smith@email.com',
    'hashed_password'
);

-- Get customer order history
CALL sp_Get_Customer_Orders(1);

-- Get customer statistics
CALL sp_Get_Customer_Stats(1);

-- View top customers
CALL sp_Top_Customers(10);
```

### 4. Staff Operations

```sql
-- Add new staff member
CALL sp_Add_Staff(
    'Jane Doe',
    '5559876543',
    'jane.doe@restaurant.com'
);

-- Assign staff to order
CALL sp_Assign_Staff_To_Order(
    1,          -- Staff ID
    11,         -- Order ID
    'Serves'    -- Interaction Type: 'Serves', 'Prepares', or 'Delivers'
);

-- View staff performance
CALL sp_Staff_Performance_Report(1);

-- View all staff rankings
CALL sp_Staff_Performance_Ranking();
```

### 5. Collecting Feedback

```sql
-- Submit customer feedback
CALL sp_Submit_Feedback(
    1,              -- Customer ID
    11,             -- Order ID
    1,              -- Staff ID
    1,              -- Item ID
    4.5,            -- Staff Rating (0-5)
    4.8,            -- Item Rating (0-5)
    'Great service and delicious food!'  -- Comments
);

-- View feedback for an order
CALL sp_Get_Order_Feedback(11);

-- View feedback summary
SELECT * FROM vw_Feedback_Summary LIMIT 10;
```

## 📊 Reports & Analytics

### Daily Operations

```sql
-- Today's overview
SELECT * FROM vw_Today_Overview;

-- Active orders right now
SELECT * FROM vw_Active_Orders;

-- Current table status
SELECT * FROM vw_Table_Status;

-- Today's bookings
SELECT * FROM Books_For 
WHERE DATE(Booking_Time) = CURDATE()
ORDER BY Booking_Time;
```

### Sales Reports

```sql
-- Daily revenue
CALL sp_Daily_Revenue('2026-02-09');

-- Monthly revenue
CALL sp_Monthly_Revenue(2026, 2);

-- Revenue comparison (Today vs Yesterday)
CALL sp_Revenue_Comparison();

-- View daily sales
SELECT * FROM vw_Daily_Sales 
WHERE Sale_Date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY);
```

### Menu Performance

```sql
-- Top selling items
CALL sp_Top_Selling_Items(10);

-- Least selling items
CALL sp_Least_Selling_Items(10);

-- Category performance
CALL sp_Category_Sales_Report();

-- Popular items view
SELECT * FROM vw_Popular_Items LIMIT 10;
```

### Customer Analytics

```sql
-- Top customers by spending
CALL sp_Top_Customers(10);

-- Customer loyalty tiers
SELECT * FROM vw_Customer_Loyalty 
ORDER BY Total_Spent DESC;

-- Customer retention analysis
SELECT 
    CASE 
        WHEN Total_Orders = 1 THEN 'One-time'
        WHEN Total_Orders BETWEEN 2 AND 5 THEN 'Occasional'
        WHEN Total_Orders BETWEEN 6 AND 10 THEN 'Regular'
        ELSE 'Loyal'
    END AS Customer_Type,
    COUNT(*) AS Count
FROM vw_Customer_Loyalty
GROUP BY Customer_Type;
```

## 🔍 Useful Views

```sql
-- Customer order details
SELECT * FROM vw_Customer_Order_Details 
WHERE Customer_ID = 1;

-- Menu with availability
SELECT * FROM vw_Menu 
WHERE Availability_Status = 'Available';

-- Staff performance
SELECT * FROM vw_Staff_Performance 
ORDER BY Total_Revenue_Generated DESC;

-- Popular items
SELECT * FROM vw_Popular_Items 
ORDER BY Total_Quantity_Sold DESC 
LIMIT 10;

-- Daily sales
SELECT * FROM vw_Daily_Sales 
ORDER BY Sale_Date DESC 
LIMIT 7;
```

## 🎯 Quick Reference

### Order Status Flow
```
Pending → Preparing → Ready → Served → Completed
```

### Common Item IDs (Sample Data)
- 1: Margherita Pizza ($12.99)
- 3: Grilled Chicken ($15.99)
- 4: Pasta Carbonara ($13.99)
- 8: Burger Deluxe ($11.99)
- 23: Iced Tea ($2.99)

### Common Customer IDs (Sample Data)
- 1: John Doe
- 2: Jane Smith
- 3: Mike Johnson

### Common Staff IDs (Sample Data)
- 1: Alice Cooper
- 2: Bob Martin
- 3: Carol Davis

## ⚠️ Important Notes

1. **Order Amount Auto-Calculation**: Order totals are automatically calculated when you add/remove items
2. **Table Booking**: System prevents double-booking within 2-hour windows
3. **Staff Ratings**: Automatically updated when new feedback is submitted
4. **Parcel Orders**: Automatically create Parcel records when order type is 'Parcel'

## 🆘 Troubleshooting

### Can't add item to order
- Check if item is available: `SELECT * FROM Items WHERE Item_ID = X;`
- Ensure order exists: `SELECT * FROM Orders WHERE Order_ID = X;`

### Table booking fails
- Check table capacity: `SELECT * FROM Dining_Tables WHERE Table_Number = X;`
- Check for conflicts: `CALL sp_Get_Available_Tables(number_of_people);`

### Order total incorrect
- Recalculate: `CALL sp_Calculate_Order_Total(order_id);`

## 📚 More Information

- Full documentation: `documentation/README.md`
- All queries: `queries/useful_queries.sql`
- Schema details: `documentation/SCHEMA.md` (if created)

---

**Happy Restaurant Managing! 🍕🍔🍰**
