create database if not exists  RetailDB_3;

use RetailDB_3;


-- 1 customers 
create table if not exists Customers (
customer_id int primary key auto_increment,
name varchar(100),
city varchar(100),
email varchar(100) not null unique,
signup_date date);

select * from customers;


  # 2  suppliers

create table if not exists Suppliers( 
supplier_id int primary key auto_increment,
supplier_name varchar(100), 
contact_email varchar(100), 
city varchar(50) );


 # 3 Shippers 
create table if not exists  Shippers ( 
shipper_id int primary key auto_increment, 
shipper_name varchar(100), 
contact varchar(100) );


# 4. Payment Methods 
create table if not exists Payment_Methods ( 
payment_id int primary key auto_increment, 
payment_type varchar(50) unique );


# 5. Products 
create table if not exists Products ( 
product_id int primary key auto_increment, 
product_name varchar(100), 
category varchar(50), 
price decimal(10,2), 
stock_qty int, 
supplier_id int, 
foreign key (supplier_id) references Suppliers(supplier_id));



-- 6. Orders (normalized, no total_amount column) 
create table if not exists Orders ( 
order_id int primary key auto_increment, 
customer_id int, 
order_date date, 
payment_id int, 
shipper_id int, 
foreign key (customer_id) references Customers(customer_id), 
foreign key (payment_id) references Payment_Methods(payment_id), 
foreign key (shipper_id) references Shippers(shipper_id) );



-- 7. Order_Items 
create table if not exists Order_Items ( 
order_item_id int primary key auto_increment, 
order_id int, 
product_id int, 
quantity int, 
price_each decimal(10,2), 
foreign key (order_id) references Orders(order_id), 
foreign key (product_id) references Products(product_id) 
); 



select * from customers;
select * from Suppliers;
select * from Shippers;
select * from Payment_Methods;
select * from Products;
select * from Orders;
select * from Order_Items;


INSERT INTO Customers
(customer_id, name, email, city, signup_date)
VALUES
(1, 'Rohit Kumar', 'rohit.kumar@gmail.com', 'Delhi', '2023-01-12'),
(2, 'Sneha Sharma', 'sneha.sharma@yahoo.com', 'Mumbai', '2023-02-05'),
(3, 'Amit Patel', 'amit.patel@gmail.com', 'Ahmedabad', '2023-02-18'),
(4, 'Priya Reddy', 'priya.reddy@gmail.com', 'Hyderabad', '2023-03-02'),
(5, 'Karan Singh', 'karan.singh@outlook.com', 'Chennai', '2023-03-15');



INSERT INTO Suppliers
(supplier_id, supplier_name, contact_email, city)
VALUES
(1, 'Reliance Digital', 'support@reliance.com', 'Mumbai'),
(2, 'Croma Electronics', 'info@croma.com', 'Delhi');


INSERT INTO Shippers
(shipper_id, shipper_name, contact)
VALUES
(1, 'Blue Dart', 'contact@bluedart.com'),
(2, 'DTDC', 'support@dtdc.com'),
(3, 'Delhivery', 'help@delhivery.com'),
(4, 'Ecom Express', 'info@ecomexpress.in'),
(5, 'XpressBees', 'care@xpressbees.com');


INSERT INTO Payment_Methods
(payment_id, payment_type)
VALUES
(5, 'Cash'),
(2, 'Credit Card'),
(3, 'Debit Card'),
(7, 'EMI');


INSERT INTO Products
(product_id, product_name, category, price, stock_qty, supplier_id)
VALUES
(1, 'iPhone 15', 'Electronics', 80000.00, 50, 1),
(2, 'Samsung Galaxy S24', 'Electronics', 75000.00, 40, 2),
(3, 'Noise Smartwatch', 'Wearables', 5200.00, 100, 1);


INSERT INTO Orders
(order_id, customer_id, order_date, payment_id, shipper_id)
VALUES
(1, 1, '2024-01-05', 5, 3),
(2, 2, '2024-01-06', 2, 5),
(3, 3, '2024-01-07', 7, 2),
(4, 4, '2024-01-08', 3, 1);


INSERT INTO Order_Items
(order_item_id, order_id, product_id, quantity, price_each)
VALUES
(1, 1, 1, 2, 80000.00),
(2, 1, 3, 1, 5200.00),
(3, 2, 2, 1, 75000.00),
(4, 2, 3, 2, 5200.00);



SELECT * FROM Customers;
SELECT * FROM Suppliers;
SELECT * FROM Shippers;
SELECT * FROM Payment_Methods;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM Order_Items;


-- 1  Find the total revenue collected by each shipper

select s.shipper_id 
,sum(oi.price_each) from shippers as s
join orders as o 
on s.shipper_id = o.shipper_id
join order_items as oi
on o.order_id = oi.order_id
group by s.shipper_id ;


-- 2. Show the top 5 highest-spending customers along with their total payments

select  c.customer_id , c.name,
sum(oi.price_each) AS total_payments
 from customers as c 
join orders as o 
on c.customer_id = o.customer_id
join order_items  as oi
on o.order_id = oi.order_id 
group by c.customer_id , c.name 
order by c.customer_id , c.name desc 
limit 5;


-- 3. Find product categories where the average selling price is greater than 8000.

select category ,
avg(price) as avgs
from Products 
group by category 
having avg(price) >= 8000;


-- 4. Show the total number of orders placed per city, sorted by highest to lowest

select
    c.city,
    COUNT(o.order_id)  as total_orders
from customers as c
join orders as o
    on c.customer_id = o.customer_id
group by c.city
order by  total_orders DESC;


-- 5. Find suppliers who supply more than 1 product category. 

select
    s.supplier_id,
    s.supplier_name,
    count(distinct p.category) as total_categories
from suppliers as s
join products as p
    on s.supplier_id = p.supplier_id
group by s.supplier_id, s.supplier_name
having count(distinct p.category) > 1;


-- 6. Show each order along with the number of items it contains.

select o.order_id , count(quantity) from orders as o 
join Order_Items  as oi 
on o. order_id  = oi.order_id 
group by order_id ;


-- 7. Find customers who have spent more than the average spending of all 
-- customers.

with customer_spending as (
    select o.customer_id,
    sum(oi.quantity * oi.price_each) as total
    from orders o
    join order_items oi
    on o.order_id = oi.order_id
    group by o.customer_id
)
select *
from customer_spending
where total > (
    select avg(total)
    from customer_spending
);


-- 8. List all products whose price is higher than the average product price in their 
-- category.

select p.category , oi.product_id  ,
sum(oi.quantity * oi.price_each) as total
from products as p
join order_items as oi 
on p.product_id = oi.product_id
group by p.category , product_id 
having total > (
   select avg(quantity * price_each)
    from order_items
);



-- 9. Show customers who placed at least one order with total_amount greater than 
-- 50,000. 



select
    c.customer_id,
    c.name,
    o.order_id
from customers as c
join orders as o
    on c.customer_id = o.customer_id
join order_items as oi
    on o.order_id = oi.order_id
group by c.customer_id, c.name, o.order_id
having SUM(oi.quantity * oi.price_each) > 50000;


-- 10. Find customers who placed more orders than the average number of orders per 
-- customer.
    
SELECT
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS total_orders
FROM customers AS c
JOIN orders AS o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
HAVING total_orders > (
    SELECT AVG(order_count)
    FROM (
        SELECT COUNT(order_id) AS order_count
        FROM orders
        GROUP BY customer_id
    ) AS temp
);


-- 11. Find the most expensive product(s) in the catalog.

-- 1)  normal way 
select  * 
from Products
order by price  desc limit 2 ;

-- 2)  from sub query
select  * from
products 
where price = ( select max(price) from products );



-- 12. Rank customers based on their total spending.

select c.customer_id ,
 c.name ,
sum(oi.quantity * oi.price_each) as total_price,
 DENSE_RANK() OVER (
ORDER BY SUM(oi.quantity * oi.price_each) DESC ) as customer_rank 
from customers as c 
join orders as o
on c.customer_id = o.customer_id  
join order_items as oi 
on o.order_id = oi.order_id 
group by  c.customer_id , c.name ;

-- 13. Find cumulative sales amount by order date. 	

select 
o.order_date , 
sum(oi.quantity * oi.price_each),
SUM(SUM(oi.quantity * oi.price_each))
    OVER (ORDER BY o.order_date) AS cumulative_salesfrom  
from orders as o 
join Order_Items as oi 
on o.order_id = oi.order_id
group by order_date 
order by order_date;


-- 14. Get each customer’s order count and show their percentage contribution. 

select 
c.customer_id ,
c.name ,
count(o.order_id)as order_count,
round( count(order_id)* 100/
sum(count(order_id)) over(),2) as percentage_contribution 
from customers as c 
join orders as o 
on c.customer_id  = o.customer_id
group by c.customer_id ,
c.name
order by order_count DESC;



-- 15. Show the most recent order per customer. 

select *
from (
    select
        c.customer_id,
        c.name,
        o.order_id,
        o.order_date,

        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id
            order by o.order_date DESC
        ) AS rn

    from Customers AS c
    join Orders AS o
    on c.customer_id = o.customer_id
) AS temp;


-- 16. List each product with its sales quantity and rank products within each category 
-- by total sales. 


select
    p.product_id,
    p.product_name,
    p.category ,
sum(oi.quantity) as sum_of_qty , 
rank()  over(partition by p.category
order by sum(oi.quantity) desc 
) product_rank

from products as p 
join order_items as oi 
on p.product_id  = oi.product_id

group by p.product_id,
    p.product_name,
    p.category;



-- 17. Categorize products as ‘High’, ‘Medium’, or ‘Low’ price using CASE.



WITH product_category AS (
    SELECT
        product_id,
        product_name,
        price,
        CASE
            WHEN price >= 50000 THEN 'High'
            WHEN price >= 10000 THEN 'Medium'
            ELSE 'Low'
        END AS price_category

    FROM Products
)
SELECT *
FROM product_category;




-- 18. Use a CTE to find top 3 customers by spending.

with customer_spending as (
    select
        c.customer_id,
        c.name,
        sum(oi.quantity * oi.price_each) AS total_spending

    from Customers as c
    join Orders as o
    on c.customer_id = o.customer_id

    join Order_Items as oi
    on o.order_id = oi.order_id

    GROUP BY c.customer_id, c.name
)

select *
from customer_spending
order by total_spending desc
limit 3;





-- 19. Classify customers by loyalty based on number of orders.

WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.name,
        COUNT(o.order_id) AS total_orders

    FROM Customers AS c
    LEFT JOIN Orders AS o
    ON c.customer_id = o.customer_id

    GROUP BY c.customer_id, c.name
)

SELECT
    customer_id,
    name,
    total_orders,

    CASE
        WHEN total_orders >= 5 THEN 'High Loyalty'
        WHEN total_orders >= 3 THEN 'Medium Loyalty'
        ELSE 'Low Loyalty'
    END AS loyalty_status

FROM customer_orders;



-- 20. Find monthly revenue growth percentage compared to previous month.

with monthly_sales as (
select
month(order_date) as month,
sum(oi.quantity * oi.price_each) as revenue

from Orders as o
join Order_Items as oi
on o.order_id = oi.order_id

group by  month(order_date)
)

select
month,
revenue,
LAG(revenue) OVER(ORDER BY month) AS previous_revenue,
ROUND(
(revenue - LAG(revenue) OVER(ORDER BY month))
/ LAG(revenue) OVER(ORDER BY month) * 100, 2
) AS growth_percentage

FROM monthly_sales;


-- 21. Find top 2 customers per city based on total spending. 

WITH customer_spending AS (
    SELECT
        c.customer_id,
        c.name,
        c.city,
        SUM(oi.quantity * oi.price_each) AS total_spending

    FROM Customers AS c
    JOIN Orders AS o
    ON c.customer_id = o.customer_id

    JOIN Order_Items AS oi
    ON o.order_id = oi.order_id

    GROUP BY c.customer_id, c.name, c.city
),

customer_rank AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY total_spending DESC
        ) AS ranking

    FROM customer_spending
)

SELECT *
FROM customer_rank
WHERE ranking <= 2;
 

-- 22  Find top 3 cities with highest sales revenue including shipper name.

select c.city ,
 s.shipper_name,
sum(oi.quantity * price_each) as  sales_revanue 
from customers as c 
join orders  as o 
on c.customer_id = o.customer_id
join Order_Items as oi 
on o.order_id = oi.order_id
join shippers as s 
on o.shipper_id = s.shipper_id 
group by c.city ,
 s.shipper_name 
 order by sales_revanue desc
 limit 3 ;


-- 23. List all orders with customer name, product name, supplier, and shipper.

select  c.name ,
p.product_name ,
s.supplier_name ,
sp.shipper_name
from customers as c
join orders  as o 
on c.customer_id = o.customer_id
join Order_Items as oi 
on o.order_id = oi.order_id
join shippers as sp
on o.shipper_id = sp.shipper_id 
join products as p
on p.product_id =  oi.product_id
join suppliers as s 
on s.supplier_id = p.supplier_id;


-- 24. Show total sales per supplier along with average order value. 


select 
s.supplier_name,
p.product_name,
sum(oi.quantity * oi.price_each) as order_value ,
avg(oi.quantity * oi.price_each) as avg_order_value
from 
products as p 
join suppliers as s 
on p.supplier_id =  s.supplier_id 
join Order_Items as oi 
on p.product_id = oi.product_id
group by s.supplier_name,
p.product_name 
order by order_value ;


-- 25. Show product categories that contributed more than 30% of total sales revenue.

select p.category,
sum(oi.quantity * oi.price_each) as category_sale,
round( sum(oi.quantity * oi.price_each)*100.0/ (select sum(quantity * price_each)
from  Order_Items),2) as percentage_sales 
from  products as p 
join order_items as oi 
on p.product_id = oi.product_id 
group by p.category 
having  category_sale > 0.30 * (
select sum(quantity * price_each ) from Order_Items ) 
order by  category_sale desc; 







SELECT * FROM Customers;
SELECT * FROM Suppliers;
SELECT * FROM Shippers;
SELECT * FROM Payment_Methods;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM Order_Items;









