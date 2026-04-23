CREATE TABLE customer (
	customer_id SERIAL PRIMARY KEY,
	full_name VARCHAR(100),
	email VARCHAR(100),
	phone VARCHAR(15)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    total_amount DECIMAL(10,2),
	order_date DATE
);

-- 1. View hiển thị thông tin đơn hàng (ẩn email, phone)
CREATE VIEW v_order_summary AS
SELECT 
    c.full_name,
    o.total_amount,
    o.order_date
FROM customer c
INNER JOIN orders o 
    ON c.customer_id = o.customer_id;

-- 2. Xem dữ liệu từ view
SELECT * FROM v_order_summary;


-- 3. View các đơn hàng >= 1 triệu
CREATE VIEW v_high_value_orders AS
SELECT 
    c.full_name,
    o.total_amount,
    o.order_date
FROM customer c
INNER JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE o.total_amount >= 1000000;

-- 4. Update dữ liệu thông qua view
UPDATE v_high_value_orders
SET total_amount = 1500000
WHERE full_name = 'Nguyen Van A';


-- 5. View thống kê doanh thu theo tháng
CREATE VIEW v_monthly_sales AS
SELECT 
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(total_amount) AS total_revenue
FROM orders
GROUP BY 
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date)
ORDER BY year, month;


-- 6. DROP VIEW
DROP VIEW v_order_summary;


-- 7. Ví dụ MATERIALIZED VIEW
CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT 
    EXTRACT(YEAR FROM order_date) AS year,
    EXTRACT(MONTH FROM order_date) AS month,
    SUM(total_amount) AS total_revenue
FROM orders
GROUP BY 
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date);

-- Refresh dữ liệu materialized view
REFRESH MATERIALIZED VIEW mv_monthly_sales;

-- Xóa materialized view
DROP MATERIALIZED VIEW mv_monthly_sales;