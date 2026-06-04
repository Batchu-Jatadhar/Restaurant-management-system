# MySQL Setup in VS Code

## Prerequisites
1. **Install MySQL Server** (if not already installed)
   - Download from: https://dev.mysql.com/downloads/mysql/
   - During installation, set root password
   - Ensure MySQL service is running

2. **Install MySQL Extension for VS Code**
   - Open VS Code Extensions (Ctrl+Shift+X)
   - Search for "MySQL" by Jun Han
   - Click Install

## Connect to MySQL in VS Code

1. **Open MySQL Extension**
   - Click the MySQL icon in the left sidebar
   - Click "+" to add connection

2. **Connection Details**
   ```
   Host: localhost
   Port: 3306
   Username: root
   Password: [your-password]
   ```

3. **Save Connection**

## Install the Database

### Option 1: Using VS Code MySQL Extension
1. Right-click your connection → "New Query"
2. Open `INSTALL.sql`
3. Change all `SOURCE` commands to full paths:
   ```sql
   SOURCE C:/Users/batch_dcahfiw/Downloads/restaurant_management_system/restaurant_management_system/database/01_create_database.sql;
   ```
4. Execute the script

### Option 2: Using MySQL Command Line (RECOMMENDED)
```bash
cd C:\Users\batch_dcahfiw\Downloads\restaurant_management_system\restaurant_management_system
mysql -u root -p < INSTALL.sql
```

### Option 3: Manual Step-by-Step
Execute files in this order:
1. `database/01_create_database.sql`
2. `database/02_create_entity_tables.sql`
3. `database/03_create_relationship_tables.sql`
4. `triggers/create_triggers.sql`
5. `procedures/01_order_procedures.sql`
6. `procedures/02_table_procedures.sql`
7. `procedures/03_customer_staff_procedures.sql`
8. `procedures/04_reporting_procedures.sql`
9. `views/create_views.sql`
10. `sample_data/insert_sample_data.sql` (optional)

## Verify Installation

```sql
USE restaurant_management;
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'restaurant_management';
SHOW TRIGGERS;
```

## Quick Test

```sql
-- View today's overview
SELECT * FROM vw_Today_Overview;

-- Create a test order
CALL sp_Place_Order(1, 1, 'Dine-in');
CALL sp_Add_Item_To_Order(1, 1, 2);
CALL sp_Get_Order_Details(1);
```
