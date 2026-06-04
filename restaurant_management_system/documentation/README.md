# Restaurant Management System - Database

A comprehensive MySQL database system for managing restaurant operations including orders, customers, staff, menu items, table reservations, and feedback.

## 📋 Table of Contents

- [Features](#features)
- [Database Schema](#database-schema)
- [Installation](#installation)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Documentation](#documentation)

## ✨ Features

### Core Functionality
- **Customer Management**: Registration, order history, loyalty tracking
- **Order Management**: Dine-in and parcel orders, real-time status tracking
- **Menu Management**: Items, categories, pricing, availability
- **Table Management**: Reservations, occupancy tracking, assignments
- **Staff Management**: Performance tracking, workload distribution
- **Feedback System**: Customer ratings and comments
- **Admin Controls**: System-wide management and oversight

### Advanced Features
- **Automated Triggers**: Auto-update ratings, prevent double bookings
- **Stored Procedures**: 30+ procedures for common operations
- **Views**: 12 pre-built views for reporting
- **Analytics**: Sales reports, performance metrics, trend analysis
- **Data Validation**: Constraints and checks for data integrity

## 🗂️ Database Schema

### Main Entities
1. **Customer** - Customer information and credentials
2. **Dining_Tables** - Table configuration and status
3. **Items** - Menu items with categories and pricing
4. **Staff** - Employee information and ratings
5. **Orders** - Order transactions and status
6. **Parcel** - Takeout/delivery order details
7. **Feedback** - Customer ratings and reviews
8. **Admin** - System administrators

### Relationships
- **Books_For**: Customer table reservations
- **Attends_To**: Customer table check-ins
- **Order_Items**: Items in each order
- **Table_Has_Order**: Orders assigned to tables
- **Staff_Interacts_Order**: Staff-order assignments
- **Staff_Serves_Items**: Staff service tracking
- **Admin_Manages_***: Admin oversight relationships

## 🚀 Installation

### Prerequisites
- MySQL Server 8.0 or higher
- MySQL Workbench (optional, for GUI)
- Command line access or database client

### Step-by-Step Installation

1. **Clone or download this repository**
   ```bash
   git clone <repository-url>
   cd restaurant_management_system
   ```

2. **Execute SQL scripts in order**
   
   **Method 1: Using MySQL Command Line**
   ```bash
   # Navigate to the project directory
   cd restaurant_management_system

   # Execute scripts in order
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

   **Method 2: Using MySQL Workbench**
   - Open MySQL Workbench
   - Connect to your database
   - Open each SQL file and execute in the order shown above

3. **Verify Installation**
   ```sql
   USE restaurant_management;
   SHOW TABLES;
   SELECT COUNT(*) FROM Customer;
   ```

## 📖 Usage

### Common Operations

#### 1. Place a New Order
```sql
-- Create order
CALL sp_Place_Order(1, 1, 'Dine-in');
-- Returns: New_Order_ID

-- Add items to order
CALL sp_Add_Item_To_Order(1, 1, 2);  -- 2 Pizzas
CALL sp_Add_Item_To_Order(1, 23, 2); -- 2 Iced Teas
```

#### 2. Book a Table
```sql
CALL sp_Book_Table(
    1,                          -- Customer ID
    3,                          -- Table Number
    '2026-02-10 19:00:00',     -- Booking Time
    4                           -- Number of People
);
```

#### 3. Get Customer Order History
```sql
CALL sp_Get_Customer_Orders(1);
```

#### 4. View Today's Sales
```sql
SELECT * FROM vw_Today_Overview;
```

#### 5. Generate Daily Revenue Report
```sql
CALL sp_Daily_Revenue('2026-02-09');
```

### Using Views

```sql
-- Customer orders
SELECT * FROM vw_Customer_Order_Details 
WHERE Customer_ID = 1;

-- Popular menu items
SELECT * FROM vw_Popular_Items 
ORDER BY Total_Quantity_Sold DESC 
LIMIT 10;

-- Staff performance
SELECT * FROM vw_Staff_Performance;

-- Table status
SELECT * FROM vw_Table_Status;
```

## 📁 Project Structure

```
restaurant_management_system/
│
├── database/
│   ├── 01_create_database.sql          # Database creation
│   ├── 02_create_entity_tables.sql     # Main entity tables
│   └── 03_create_relationship_tables.sql # Relationship tables
│
├── triggers/
│   └── create_triggers.sql              # Automated triggers
│
├── procedures/
│   ├── 01_order_procedures.sql          # Order management
│   ├── 02_table_procedures.sql          # Table/booking management
│   ├── 03_customer_staff_procedures.sql # Customer & staff operations
│   └── 04_reporting_procedures.sql      # Analytics & reports
│
├── views/
│   └── create_views.sql                 # Pre-built views
│
├── queries/
│   └── useful_queries.sql               # Common query examples
│
├── sample_data/
│   └── insert_sample_data.sql           # Test data
│
└── documentation/
    ├── README.md                        # This file
    ├── SCHEMA.md                        # Database schema details
    ├── PROCEDURES.md                    # Procedure documentation
    └── QUERIES.md                       # Query examples
```

## 🔧 Configuration

### Password Security
The sample data uses SHA2 hashing for passwords. In production:
- Use stronger hashing algorithms (bcrypt, argon2)
- Implement password policies
- Use prepared statements to prevent SQL injection

### Performance Optimization
- Indexes are pre-configured on foreign keys and frequently queried columns
- Consider adding more indexes based on your query patterns
- Monitor slow queries and optimize as needed

## 📊 Key Stored Procedures

### Order Management
- `sp_Place_Order` - Create new order
- `sp_Add_Item_To_Order` - Add items to order
- `sp_Remove_Item_From_Order` - Remove items
- `sp_Update_Order_Status` - Change order status
- `sp_Cancel_Order` - Cancel order

### Table Management
- `sp_Book_Table` - Make reservation
- `sp_Check_In_Table` - Customer check-in
- `sp_Get_Available_Tables` - Find available tables
- `sp_Clear_Table` - Reset table

### Reporting
- `sp_Daily_Revenue` - Daily sales report
- `sp_Top_Selling_Items` - Best sellers
- `sp_Top_Customers` - Loyalty ranking
- `sp_Staff_Performance_Ranking` - Staff metrics

## 🎯 Sample Queries

See `queries/useful_queries.sql` for 22+ example queries including:
- Customer order history
- Menu item popularity
- Staff performance
- Revenue analytics
- Table utilization
- Feedback analysis

## 🛡️ Data Integrity

### Triggers
- Auto-update staff ratings from feedback
- Prevent table double-booking
- Validate order amounts
- Auto-create parcel records
- Free tables on order completion

### Constraints
- Foreign key relationships
- Check constraints on ratings (0-5)
- Unique constraints on emails/phones
- Not null constraints on critical fields

## 📈 Analytics & Reporting

### Available Reports
1. Daily/Monthly revenue
2. Top selling items
3. Customer loyalty tiers
4. Staff performance rankings
5. Peak hours analysis
6. Category-wise sales
7. Table utilization
8. Feedback summaries

## 🤝 Contributing

This is a course project. For improvements:
1. Test all changes thoroughly
2. Document new procedures/views
3. Update schema documentation
4. Add sample data for new features

## 📝 License

This project is created for educational purposes as part of a DBMS course.

## 👥 Authors

- [Your Name] - Initial work

## 🙏 Acknowledgments

- Course instructor and teaching assistants
- MySQL documentation
- Database design best practices

## 📞 Support

For issues or questions:
- Check the documentation in `/documentation`
- Review example queries in `/queries`
- Refer to procedure documentation

---

**Note**: This is a semester project. Make sure to customize and extend based on your specific requirements!
