# Stored Procedures Reference Guide

Complete documentation for all stored procedures in the Restaurant Management System.

## 📑 Table of Contents

1. [Order Management Procedures](#order-management-procedures)
2. [Table Management Procedures](#table-management-procedures)
3. [Customer & Staff Procedures](#customer--staff-procedures)
4. [Reporting & Analytics Procedures](#reporting--analytics-procedures)

---

## Order Management Procedures

### sp_Place_Order
Creates a new order in the system.

**Parameters:**
- `p_customer_id` (INT) - Customer placing the order
- `p_staff_id` (INT) - Staff member handling the order
- `p_order_type` (ENUM) - 'Dine-in' or 'Parcel'

**Returns:** New_Order_ID and success message

**Example:**
```sql
CALL sp_Place_Order(1, 1, 'Dine-in');
-- Returns: New_Order_ID = 11
```

---

### sp_Add_Item_To_Order
Adds an item to an existing order.

**Parameters:**
- `p_order_id` (INT) - Order to add item to
- `p_item_id` (INT) - Menu item to add
- `p_quantity` (INT) - Quantity to add

**Behavior:**
- Validates item availability
- Updates or inserts order item
- Auto-recalculates order total

**Example:**
```sql
CALL sp_Add_Item_To_Order(11, 1, 2);  -- Add 2 pizzas to order 11
```

---

### sp_Remove_Item_From_Order
Removes or reduces item quantity in an order.

**Parameters:**
- `p_order_id` (INT) - Order ID
- `p_item_id` (INT) - Item to remove
- `p_quantity` (INT) - Quantity to remove

**Behavior:**
- If quantity >= current quantity: removes item completely
- Otherwise: reduces quantity
- Auto-recalculates order total

**Example:**
```sql
CALL sp_Remove_Item_From_Order(11, 1, 1);  -- Remove 1 pizza
```

---

### sp_Update_Order_Status
Changes the status of an order.

**Parameters:**
- `p_order_id` (INT) - Order to update
- `p_new_status` (ENUM) - 'Pending', 'Preparing', 'Ready', 'Served', 'Completed'

**Example:**
```sql
CALL sp_Update_Order_Status(11, 'Preparing');
```

---

### sp_Cancel_Order
Cancels an order (cannot cancel completed/served orders).

**Parameters:**
- `p_order_id` (INT) - Order to cancel
- `p_reason` (TEXT) - Cancellation reason

**Example:**
```sql
CALL sp_Cancel_Order(11, 'Customer requested cancellation');
```

---

### sp_Get_Order_Details
Retrieves complete order information.

**Parameters:**
- `p_order_id` (INT) - Order ID

**Returns:** 
- Order header (customer, staff, time, amount, status)
- Order items (item details, quantities, prices)

**Example:**
```sql
CALL sp_Get_Order_Details(11);
```

---

### sp_Calculate_Order_Total
Recalculates and updates order total.

**Parameters:**
- `p_order_id` (INT) - Order to recalculate

**Returns:** Order ID and calculated total

**Example:**
```sql
CALL sp_Calculate_Order_Total(11);
```

---

## Table Management Procedures

### sp_Book_Table
Creates a table reservation.

**Parameters:**
- `p_customer_id` (INT) - Customer making reservation
- `p_table_number` (INT) - Table to book
- `p_booking_time` (DATETIME) - Reservation time
- `p_num_people` (INT) - Number of guests

**Validations:**
- Checks table capacity
- Prevents double-booking (2-hour window)

**Example:**
```sql
CALL sp_Book_Table(1, 3, '2026-02-10 19:00:00', 4);
```

---

### sp_Check_In_Table
Checks in a customer to their table.

**Parameters:**
- `p_customer_id` (INT) - Customer ID
- `p_table_number` (INT) - Table number

**Actions:**
- Creates attendance record
- Updates table status to occupied

**Example:**
```sql
CALL sp_Check_In_Table(1, 3);
```

---

### sp_Assign_Order_To_Table
Links an order to a table.

**Parameters:**
- `p_table_number` (INT) - Table number
- `p_order_id` (INT) - Order ID

**Example:**
```sql
CALL sp_Assign_Order_To_Table(3, 11);
```

---

### sp_Clear_Table
Clears a table and makes it available.

**Parameters:**
- `p_table_number` (INT) - Table to clear

**Example:**
```sql
CALL sp_Clear_Table(3);
```

---

### sp_Get_Available_Tables
Finds available tables for a party size.

**Parameters:**
- `p_num_people` (INT) - Number of guests

**Returns:** Available tables with capacity info

**Example:**
```sql
CALL sp_Get_Available_Tables(4);
```

---

### sp_Get_Table_Status
Gets detailed status of a specific table.

**Parameters:**
- `p_table_number` (INT) - Table number

**Returns:** Table capacity, status, customer, order info

**Example:**
```sql
CALL sp_Get_Table_Status(3);
```

---

### sp_Get_All_Tables_Overview
Overview of all tables in restaurant.

**Returns:** All tables with status, occupancy, duration

**Example:**
```sql
CALL sp_Get_All_Tables_Overview();
```

---

### sp_Get_Customer_Bookings
Retrieves all bookings for a customer.

**Parameters:**
- `p_customer_id` (INT) - Customer ID

**Returns:** Past, current, and upcoming reservations

**Example:**
```sql
CALL sp_Get_Customer_Bookings(1);
```

---

### sp_Cancel_Booking
Cancels a table reservation.

**Parameters:**
- `p_customer_id` (INT) - Customer ID
- `p_table_number` (INT) - Table number
- `p_booking_time` (DATETIME) - Booking time

**Example:**
```sql
CALL sp_Cancel_Booking(1, 3, '2026-02-10 19:00:00');
```

---

## Customer & Staff Procedures

### sp_Register_Customer
Registers a new customer.

**Parameters:**
- `p_name` (VARCHAR) - Customer name
- `p_phone` (VARCHAR) - Phone number
- `p_email` (VARCHAR) - Email address
- `p_password` (VARCHAR) - Password (should be hashed)

**Returns:** New customer ID

**Example:**
```sql
CALL sp_Register_Customer(
    'John Smith',
    '5551234567',
    'john@email.com',
    SHA2('password', 256)
);
```

---

### sp_Get_Customer_Orders
Retrieves order history for a customer.

**Parameters:**
- `p_customer_id` (INT) - Customer ID

**Returns:** All orders with items, staff, and details

**Example:**
```sql
CALL sp_Get_Customer_Orders(1);
```

---

### sp_Get_Customer_Stats
Get customer statistics and metrics.

**Parameters:**
- `p_customer_id` (INT) - Customer ID

**Returns:** 
- Total orders
- Total spent
- Average order value
- Last order date
- Feedback statistics

**Example:**
```sql
CALL sp_Get_Customer_Stats(1);
```

---

### sp_Update_Customer_Profile
Updates customer information.

**Parameters:**
- `p_customer_id` (INT) - Customer ID
- `p_name` (VARCHAR) - New name (NULL to keep current)
- `p_phone` (VARCHAR) - New phone (NULL to keep current)
- `p_email` (VARCHAR) - New email (NULL to keep current)

**Example:**
```sql
CALL sp_Update_Customer_Profile(1, NULL, '5559999999', NULL);
-- Updates only phone, keeps name and email
```

---

### sp_Add_Staff
Adds a new staff member.

**Parameters:**
- `p_name` (VARCHAR) - Staff name
- `p_phone` (VARCHAR) - Phone number
- `p_email` (VARCHAR) - Email address

**Returns:** New staff ID

**Example:**
```sql
CALL sp_Add_Staff('Jane Doe', '5559876543', 'jane@restaurant.com');
```

---

### sp_Assign_Staff_To_Order
Assigns staff member to an order.

**Parameters:**
- `p_staff_id` (INT) - Staff ID
- `p_order_id` (INT) - Order ID
- `p_interaction_type` (ENUM) - 'Serves', 'Prepares', 'Delivers'

**Example:**
```sql
CALL sp_Assign_Staff_To_Order(1, 11, 'Serves');
```

---

### sp_Staff_Performance_Report
Detailed performance metrics for a staff member.

**Parameters:**
- `p_staff_id` (INT) - Staff ID

**Returns:**
- Orders handled
- Revenue generated
- Average ratings
- Items served

**Example:**
```sql
CALL sp_Staff_Performance_Report(1);
```

---

### sp_Get_All_Active_Staff
Lists all active staff members.

**Returns:** All active staff with ratings and employment duration

**Example:**
```sql
CALL sp_Get_All_Active_Staff();
```

---

### sp_Update_Staff_Rating
Manually updates staff rating.

**Parameters:**
- `p_staff_id` (INT) - Staff ID
- `p_new_rating` (DECIMAL) - New rating (0-5)

**Example:**
```sql
CALL sp_Update_Staff_Rating(1, 4.7);
```

---

### sp_Deactivate_Staff
Deactivates a staff member.

**Parameters:**
- `p_staff_id` (INT) - Staff ID

**Example:**
```sql
CALL sp_Deactivate_Staff(1);
```

---

### sp_Submit_Feedback
Submits customer feedback.

**Parameters:**
- `p_customer_id` (INT) - Customer ID
- `p_order_id` (INT) - Order ID
- `p_staff_id` (INT) - Staff ID (can be NULL)
- `p_item_id` (INT) - Item ID (can be NULL)
- `p_staff_rating` (DECIMAL) - Staff rating 0-5 (can be NULL)
- `p_item_rating` (DECIMAL) - Item rating 0-5 (can be NULL)
- `p_comments` (TEXT) - Comments (can be NULL)

**Example:**
```sql
CALL sp_Submit_Feedback(1, 11, 1, 1, 4.5, 4.8, 'Great service!');
```

---

### sp_Get_Order_Feedback
Retrieves feedback for an order.

**Parameters:**
- `p_order_id` (INT) - Order ID

**Returns:** All feedback related to the order

**Example:**
```sql
CALL sp_Get_Order_Feedback(11);
```

---

## Reporting & Analytics Procedures

### sp_Daily_Revenue
Daily revenue report.

**Parameters:**
- `p_date` (DATE) - Date to report on

**Returns:**
- Total orders
- Dine-in vs Parcel breakdown
- Revenue metrics

**Example:**
```sql
CALL sp_Daily_Revenue('2026-02-09');
```

---

### sp_Monthly_Revenue
Monthly revenue summary.

**Parameters:**
- `p_year` (INT) - Year
- `p_month` (INT) - Month (1-12)

**Returns:** Monthly sales breakdown

**Example:**
```sql
CALL sp_Monthly_Revenue(2026, 2);
```

---

### sp_Top_Selling_Items
Best-selling menu items.

**Parameters:**
- `p_limit` (INT) - Number of items to return

**Returns:** Top items with sales data and ratings

**Example:**
```sql
CALL sp_Top_Selling_Items(10);
```

---

### sp_Least_Selling_Items
Least popular items.

**Parameters:**
- `p_limit` (INT) - Number of items to return

**Returns:** Slow-moving items

**Example:**
```sql
CALL sp_Least_Selling_Items(10);
```

---

### sp_Top_Customers
Customer loyalty ranking.

**Parameters:**
- `p_limit` (INT) - Number of customers to return

**Returns:** Top customers by spending

**Example:**
```sql
CALL sp_Top_Customers(10);
```

---

### sp_Staff_Performance_Ranking
Ranks all staff by performance.

**Returns:** All staff with revenue and rating ranks

**Example:**
```sql
CALL sp_Staff_Performance_Ranking();
```

---

### sp_Peak_Hours_Analysis
Analyzes busy hours.

**Parameters:**
- `p_date` (DATE) - Date to analyze

**Returns:** Orders and revenue by hour

**Example:**
```sql
CALL sp_Peak_Hours_Analysis('2026-02-09');
```

---

### sp_Category_Sales_Report
Sales breakdown by menu category.

**Returns:** Revenue and ratings by category

**Example:**
```sql
CALL sp_Category_Sales_Report();
```

---

### sp_Table_Utilization_Report
Table usage statistics.

**Returns:** Usage frequency and revenue per table

**Example:**
```sql
CALL sp_Table_Utilization_Report();
```

---

### sp_Feedback_Summary_Report
Aggregated feedback statistics.

**Returns:** 
- Total feedback count
- Average ratings
- Positive/negative breakdown

**Example:**
```sql
CALL sp_Feedback_Summary_Report();
```

---

### sp_Order_Status_Distribution
Current order status breakdown.

**Returns:** Distribution of orders by status (today)

**Example:**
```sql
CALL sp_Order_Status_Distribution();
```

---

### sp_Revenue_Comparison
Compares today vs yesterday revenue.

**Returns:** Side-by-side comparison

**Example:**
```sql
CALL sp_Revenue_Comparison();
```

---

## 📝 Notes

- All procedures include error handling
- Most use transactions where appropriate
- Procedures auto-update related data (e.g., order totals)
- Some procedures trigger automatic actions (via database triggers)

## 🔗 Related Documentation

- [Quick Start Guide](QUICKSTART.md)
- [Useful Queries](../queries/useful_queries.sql)
- [Views Reference](../views/create_views.sql)
