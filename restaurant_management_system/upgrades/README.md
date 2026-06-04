# System Upgrades

## Installation

```bash
mysql -u root -p restaurant_management < upgrades/INSTALL_UPGRADES.sql
```

Or run individually:
1. `01_audit_trail.sql` - Track all data changes
2. `02_security_enhancements.sql` - Sessions & roles
3. `03_inventory_management.sql` - Stock tracking
4. `04_payment_system.sql` - Payment processing
5. `05_performance_indexes.sql` - Query optimization

## New Features

### Audit Trail
- Tracks all changes to Orders and Items
- JSON storage of old/new values

### Security
- Session management
- Role-based access (Manager, Waiter, Chef, Cashier)
- Password hashing with SHA2-256

### Inventory
- Track ingredients and stock levels
- Auto-alert on low stock
- Recipe management

### Payments
- Multiple payment methods (Cash, Card, UPI, Wallet)
- Refund processing
- Payment analytics

### Performance
- Composite indexes for common queries
- Full-text search on menu items
