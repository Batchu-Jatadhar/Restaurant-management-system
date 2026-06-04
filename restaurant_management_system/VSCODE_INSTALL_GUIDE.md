# VS CODE INSTALLATION GUIDE

## Step 1: Install MySQL Extension in VS Code

1. Open VS Code
2. Press `Ctrl+Shift+X` (Extensions)
3. Search for "MySQL" by Jun Han
4. Click Install

## Step 2: Connect to MySQL

1. Click the MySQL icon in the left sidebar
2. Click "+" to add connection
3. Enter:
   - Host: localhost
   - Port: 3306
   - Username: root
   - Password: [your MySQL password]
4. Click "Connect"

## Step 3: Run Installation Files in Order

Open and run each file by right-clicking → "Run MySQL Query":

### Base System (Required)
1. `COMPLETE_SETUP_PART1.sql` - Creates all tables
2. `triggers/create_triggers.sql` - Creates triggers
3. `procedures/01_order_procedures.sql` - Order procedures
4. `procedures/02_table_procedures.sql` - Table procedures
5. `procedures/03_customer_staff_procedures.sql` - Customer/Staff procedures
6. `procedures/04_reporting_procedures.sql` - Reporting procedures
7. `views/create_views.sql` - Creates views
8. `sample_data/insert_sample_data.sql` - Sample data (optional)

## Step 4: Verify Installation

Run this query:
```sql
USE restaurant_management;
SHOW TABLES;
SELECT * FROM vw_Today_Overview;
```

You should see 30+ tables created!

## Troubleshooting

**Can't connect to MySQL?**
- Make sure MySQL Server is running
- Check your password
- Try: localhost or 127.0.0.1

**Query fails?**
- Make sure you ran files in order
- Check for error messages
- Run one file at a time
