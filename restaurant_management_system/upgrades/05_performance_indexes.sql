-- ============================================
-- PERFORMANCE OPTIMIZATIONS
-- Additional indexes for common queries
-- ============================================

USE restaurant_management;

CREATE INDEX idx_orders_customer_time ON Orders(Customer_ID, Time);
CREATE INDEX idx_orders_status_time ON Orders(Status, Time);
CREATE INDEX idx_orders_type_status ON Orders(Order_Type, Status);

CREATE INDEX idx_feedback_date_rating ON Feedback(Feedback_Date, Staff_Rating);
CREATE INDEX idx_feedback_item_rating ON Feedback(Item_ID, Item_Rating);

CREATE INDEX idx_order_items_composite ON Order_Items(Order_ID, Item_ID, Quantity);

ALTER TABLE Items ADD FULLTEXT INDEX ft_item_search (Item_Name, Category);

CREATE INDEX idx_staff_active_rating ON Staff(Active, Rating, Hire_Date);

SELECT 'Performance indexes created successfully' AS Status;
