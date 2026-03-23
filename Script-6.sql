----String Agg

create table ecomm_gds.orders_data (
order_id int,
country varchar(50),
state varchar (50)
);

insert into ecomm_gds.orders_data values
(1, 'India', 'Maharashtra'),
(2, 'India', 'Karnataka'),	
(3, 'India', 'Maharashtra'),
(4, 'India', 'Delhi'),
(5, 'India', 'Karnataka'),
(6, 'USA', 'California'),
(7, 'USA', 'Texas'),
(8, 'USA', 'California'),
(9, 'USA', 'New York'),
(10, 'UK', 'England'),
(11, 'UK', 'Scotland'),
(12, 'UK', 'England');


SELECT
    country,
    string_agg(state, ', ') AS state_in_country
FROM ecomm_gds.orders_data
GROUP BY country;

select 
    country,
    string_agg(distinct state, ',') as state_in_country
    from ecomm_gds.orders_data
    group by country;



select 
    country,
    string_agg(distinct state, ',' order by state desc) as state_in_country
    from ecomm_gds.orders_data
    group by country;


select 
    country,
    string_agg(distinct state, '->' order by state desc) as state_in_country
    from ecomm_gds.orders_data
    group by country;

--Group By Roll Up 


create table  ecomm_gds.payment (
    payment_amount decimal(8,2),
    payment_date date,
    store_id int
    );


insert into ecomm_gds.payment values
(1200.99, '2018-01-18', 1),
(189.23, '2018-02-15', 1),
(33.43, '2018-03-03', 3),
(3002.43, '2018-02-25', 2),

(7382.10, '2019-01-11', 2),
(382.92, '2019-02-18', 1),
(322.34, '2019-03-29', 2),
(100.99, '2019-03-07', 1),

(2929.14, '2020-01-03', 2),
(499.02, '2020-02-19', 3),
(211.65, '2020-02-02', 1),
(944.11, '2020-03-14', 1),

(394.93, '2021-01-22', 2),
(500.72, '2021-01-06', 3),
(3332.23, '2021-02-23', 3),
(9499.49, '2021-03-10', 3);



temp = 
select
extract(year from payment_date) as payment_year,
store_id,
sum(payment_amount) as total_revenue
from ecomm_gds.payment
group by extract(year from payment_date) , store_id
order by payment_year, store_id;
CREATE TEMP TABLE temp AS
SELECT *
FROM ecomm_gds.payment;
SELECT *
FROM temp;

select 
extract(year from payment_date) as payment_year,
store_id,
sum(payment_amount) as total_revenue
from ecomm_gds.payment
group by rollup (extract(year from payment_date) , store_id)
order by payment_year , store_id;
SELECT * 
FROM ecomm_gds.payment
LIMIT 5;


--> Total revenue for each year 
--> Total revenue overall 
--> Total revenue for each store in a year 
select total_revenue from ecomm_gds.payment
where payment_year is null and store_id is null;

SELECT SUM(payment_amount) AS total_revenue
FROM ecomm_gds.payment
WHERE EXTRACT(YEAR FROM payment_date) IS NULL
  AND store_id IS NULL;


--> total revenue for each year 
select total_revenue from ecomm_gds.payment
where payment_year is not null and store_id is null;

--> Total revenue for each store in a year
select total_revenue from ecomm_gds.payment
where payment_year is not null and store_id is not null;

create schema if not exists ds_retail_gds;

create schema if not exists ds_inventory_ds;

create table if not exists ds_retail_gds.customers (
customer_id int primary key,
customer_name text not null,
city text not null,
segment text not null --eg. , Retail/corporate
);


create table if not exists ds_retail_gds.orders (
order_id int primary key,
customer_id int,
order_date date not null,
status text not null, --placed / shipped /delivered/cancelled 
order_total numeric (12,2) not null 
);

insert into ds_retail_gds.customers values
(101, 'Amit Sharma', 'Delhi','Retail'),
(102, 'Neha Verma', 'Mumbai','Corporate'),
(103, 'Rahul Iyer', 'Bengaluru','Retail'),
(104, 'Sneha Patil', 'Pune','Corporate'),
(105, 'Zoya Khan', 'Delhi','Retail'),
(106, 'Kunal Mehta', 'Delhi','Retail'),
(107, 'Isha Jain', 'Mumbai','Corporate'),
(108, 'Vikram Singh', 'Chennai','Retail');

insert into ds_retail_gds.orders values 
(1001,101,'2025-01-10','DELIVERED', 5400.00),
(1002,101,'2025-02-15','CANCELLED', 1200.00),
(1003,102,'2025-02-20','DELIVERED', 9800.00),
(1004,103,'2025-03-05','SHIPPED', 2300.00),
(1005,105,'2025-03-18','PLACED', 6700.00),
(1006,999,'2025-03-22','DELIVERED', 4000.00),
(1007,NULL,'2025-04-01','PLACED', 1500.00),
(1008,104,'2025-04-10','DELIVERED', 8200.00);

create table if not exists ds_inventory_ds.product (
product_id int primary key,
product_name text not null,
category text not null,
unit_price numeric(10,2) not null 
);

create table if not exists ds_inventory_ds.warehouses (
warehouse_id int primary key,
warehouse_name text not null,
city text not null
);

create table if not exists ds_inventory_ds.stock (
warehouse_id int,
product_id int,
qty_on_hand int not null,
last_restock_date date not null,
primary key (warehouse_id, product_id)
);


insert into ds_inventory_ds.product values
(1, 'iPhone 15','Electronics', 80000),
(2, 'AirPods Pro', 'Electronics', 22000),
(3, 'Office Chair', 'Furniture', 15000),
(4, 'Standing Desk', 'Furniture', 32000),
(5, 'Coffee Machine', 'Appliances', 22000),
(6, 'Monitor 27Inch', 'Electronics', 18000);


insert into ds_inventory_ds.warehouses values
(10, 'WH-North_Delhi','Delhi'),
(11, 'WH-West_Mumbai','Mumbai'),
(12, 'WH-South_Blr','Bengaluru');


insert into ds_inventory_ds.stock values
(10,1, 12, '2025-02-01'),
(10,2, 25, '2025-02-10'),
(10,6, 5, '2025-03-10'),
(11,3, 14, '2025-01-20'),
(11,4, 2, '2025-03-15'),
(12,5, 0, '2025-02-25'),
(12,6, 9, '2025-03-05');


--Delivered orders with customer details 

select * from ds_retail_gds.customers;
select * from ds_retail_gds.orders;


--Inner Join 
select 
*

from ds_retail_gds.orders o
inner join ds_retail_gds.customers c on o.customer_id = c.customer_id;


select 
o.order_id, o.order_date, o.status, o.order_total,
c.customer_name, c.city, c.segment

from ds_retail_gds.orders o
inner join ds_retail_gds.customers c on o.customer_id = c.customer_id
where o.status = 'DELIVERED';
 

--INNER jOIN WITH SUB QUERY

select 
o.order_id, o.order_date, o.status, o.order_total,
c.customer_name, c.city, c.segment

from (select * from ds_retail_gds.orders where status = 'DELIVERED') o
inner join ds_retail_gds.customers c on o.customer_id = c.customer_id;


--Customer details who have at least 2 orders 
select
c.customer_id,
c.customer_name,
count(*) as total_orders
from  ds_retail_gds.customers c
inner join ds_retail_gds.orders o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having count(*) >= 2
   ) O 


on c.customer_id = o.customer_id;


select * from ds_retail_gds.customers;

select 
*
from ds_retail_gds.customers c
left join ds_retail_gds.orders o on c.customer_id = o.customer_id;
--who has not placed any order
select 
*
from ds_retail_gds.customers c
left join ds_retail_gds.orders o on c.customer_id = o.customer_id
where o.customer_id is null;
--who are not present in the customer master table
select 
*
from ds_retail_gds.customers c
right join ds_retail_gds.orders o on c.customer_id = o.customer_id
where c.customer_id is null;

--Find customers who have not placed any orders or such type of 
--orders which has no customers
select 
* 
from ds_retail_gds.customers c
full outer join ds_retail_gds.orders o on c.customer_id = o.customer_id
where o.customer_id is null;


--the orders who has np customers 
--the customers  who has  no orders

select 
* 
from ds_retail_gds.customers c
full outer join ds_retail_gds.orders o on c.customer_id = o.customer_id
where o.customer_id is null or c.customer_id is null;

select * from ds_inventory_ds.warehouses;
select * from ds_inventory_ds.product;
select * from ds_inventory_ds.stock;

--place all products in each warehouse	

select 
*
from ds_inventory_ds.warehouses w
cross join ds_inventory_ds.product p;

--warehouse product matrix with actual stocks

select 
*
from ds_inventory_ds.warehouses w
cross join ds_inventory_ds.product p
left join ds_inventory_ds.stock s
on s.warehouse_id = w.warehouse_id and s.product_id = p.product_id;


--clearer data
select 
w.warehouse_id,
w.warehouse_name,
p.product_name,
coalesce(s.qty_on_hand , 0) as quantity_left
from ds_inventory_ds.warehouses w
cross join ds_inventory_ds.product p
left join ds_inventory_ds.stock s
on s.warehouse_id = w.warehouse_id and s.product_id = p.product_id;


--Inner join
--City was common column 
--aumtomatically one join column will be kept in final output 
select * from ds_retail_gds.customers
natural join ds_inventory_ds.warehouses;


select 
 *
 from ds_retail_gds.customers
 natural left join ds_inventory_ds.warehouses;


create schema ds_hr_gds;

create table if not exists ds_hr_gds.employees (
emp_id int primary key,
emp_name text not null,
dept text not null,
manager_id int null,
join_date date not null 
);


insert into ds_hr_gds.employees values
(1, 'Ananya (CEO)', 'Leadership', null, '2020-01-01'),
(2, 'Rohit (CTO)', 'Tech',1, '2020-06-10'),
(3, 'Meera (Eng Manager)', 'Tech',2, '2021-03-15'),
(4, 'Arjun (Senior DE)', 'Tech',3, '2023-04-12'),
(5, 'Priya (DE)', 'Tech',3, '2023-04-12'),
(6, 'Kabir (HR Head)', 'HR',1, '2021-01-10'),
(7, 'Nisha (HR Exec)', 'HR',6, '2024-02-20');

--show the reporting hierarchy
select 
e.emp_name as employee,
m.emp_name as manager,
e.dept
from ds_hr_gds.employees e
left join ds_hr_gds.employees m on e.manager_id = m.emp_id;


create schema if not exists ds_banking_gds;

create table ds_banking_gds.customers (
customer_id int primary key ,
customer_name text,
city text,
customer_type text --RETAIL / CORPORATE
);


create table ds_banking_gds.accounts (
account_id int primary key,
customer_id int,
account_type text
);

ALTER TABLE ds_banking_gds.accounts
ADD COLUMN balance numeric(12,2);



create table ds_banking_gds.transactions (
txn_id int primary key,
account_id int,
txn_date date,
txn_amount numeric(12,2),
txn_type text     ---CREADIT/DEBIT
);


insert into ds_banking_gds.customers values
(1,'Amit Sharma','Delhi','RETAIL'),
(2,'Neha Verma','Mumbai','RETAIL'),
(3,'Rahul Iyer','Bengaluru','CORPORATE'),
(4,'Sneha Patil','Pune','RETAIL'),
(5,'Zoya Khan','Delhi','CORPORATE');

INSERT INTO ds_banking_gds.accounts VALUES
(101, 1, 'SAVINGS', 120000),
(102, 1, 'CURRENT', 450000),
(103, 2, 'SAVINGS', 80000),
(104, 3, 'CURRENT', 900000),
(105, 4, 'SAVINGS', 30000),
(106, 5, 'CURRENT', 1500000);


insert into ds_banking_gds.transactions values
(1001,101,'2025-01-10',15000,'DEBIT'),
(1002,101,'2025-01-15',50000,'CREDIT'),
(1003,102,'2025-02-01',200000,'DEBIT'),
(1004,103,'2025-02-10',15000,'DEBIT'),
(1005,104,'2025-03-05',500000,'CREDIT'),
(1006,104,'2025-03-18',100000,'DEBIT'),
(1007,106,'2025-02-20',400000,'DEBIT'),
(1008,101,'2025-03-25',90000,'DEBIT'),
(1009,101,'2025-03-28',70000,'DEBIT');

--customers whose account balance is abpve the average account balance 
--(including all customers) in the bank 

select
*
from ds_banking_gds.accounts
where balance > (select avg(balance) from ds_banking_gds.accounts);

select
*
from ds_banking_gds.accounts
where balance > 513333.3333333333333333333333;


--customers who have atleast one cuurent account 
select 
*
from ds_banking_gds.accounts
where account_type = 'CURRENT';


select
distinct customer_id
from ds_banking_gds.accounts
where account_type = 'CURRENT';

select 
* 
from ds_banking_gds.customers
where customer_id in (
select 
distinct customer_id
from ds_banking_gds.accounts
where account_type = 'CURRENT'
);


--CUSTOMERS WHOSE TOTAL TRANSACTION AMOUNT > ACCOUNT BALANCE
--CUSTOMERS WHOSE ACCOUNT BALANCE IS > TRANSACTION AMOUNT
select 



from ds_banking_gds.accounts a
where a.balance < (
	select 
	sum(t.txn_amount)   ---> 15000
	from ds_banking_gds.transactions t
	where t.account_id = 101
	);
a
(101,1,'SAVINGS',120000)
acc_id = 101

select 
* 
from ds_banking_gds.accounts a
where 120000 < (245000)

-----customers with no transactions 
select distinct customer_id
from ds_banking_gds.accounts a
join ds_banking_gds.transactions t
on a.account_id = t.account_id




