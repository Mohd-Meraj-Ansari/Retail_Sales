-- Retail analysis

create table retail_sales
(
transactions_id int primary key,
sale_date date,
sale_time time,
customer_id int,	
gender varchar(15),	
age int,	
category varchar(20),
quantiy int,	
price_per_unit float,	
cogs float,
total_sale float
);

select * 
from 
retail_sales  
limit 10;

select count(*) 
from 
retail_sales;

alter table retail_sales rename column quantiy to quantity

-- data cleaning
-- check null values
SELECT *
FROM retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- delete null values
delete from retail_sales
WHERE transactions_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR price_per_unit IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- how much sales we have ?

select count(*) as total_sales from retail_sales;

-- how many customers are there ?

select count(distinct customer_id) as total_customers from retail_sales;

-- how many categories are there ?

select distinct category from retail_sales;


-- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05'
select * 
from retail_sales 
where sale_date = '2022-11-05' 
order by transactions_id;

-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 2 in the month of Nov-2022
select *
from retail_sales 
where category = 'Clothing'
and
 to_char(sale_date,'yyyy-mm') = '2022-11'
and 
quantity >= 2
order by transactions_id;

-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
select category,sum(total_sale) as total_sales
from retail_sales
group by category;

-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
select round(avg(age),2) as avg_age 
from retail_sales
where category = 'Beauty';

-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
select * from retail_sales where total_sale > 1000 order by transactions_id;

-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.

select count(transactions_id) as total_transactions,gender ,category 
from retail_sales
group by gender,category
order by category;

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
select 
year,
month,
avg_sales 
from 
(
select 
extract(year from sale_date) as year,
extract(month from sale_date) as month,
avg(total_sale) as avg_sales,
rank() over(partition by extract(year from sale_date) order by avg(total_sale) desc) as rank
from retail_sales
group by year,month
) as t1
where rank = 1;

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales
select customer_id,sum(total_sale) as total_sales 
from retail_sales
group by customer_id
order by 2 desc
limit 5; 

-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.
select 
count(distinct customer_id) as unique_customers,
category
from retail_sales
group by category;

-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <= 12, Afternoon Between 12 & 17, Evening >17)
with hourly_sale
as
(
select *,
	case
	 when extract(hour from sale_time) < 12 then 'Morning' 
	 when extract(hour from sale_time) between 12 and 17 then 'Afternoon'
	 else 'Evening'
	 end as shift
from retail_sales
) 
select count(transactions_id), shift 
from hourly_sale
group by shift;