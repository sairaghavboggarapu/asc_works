Generate the report of students and their emails exclude duplicate student records with higher id 

tbl: id, student_name,email

sol : 
select id,student_name,email,count(*)
from students 
group by 1,2,3
having count(*) > 1 --- to get duplicate records

with cte as (
select student_name,email,
row_number () over (partition by student_name order by id desc ) as rnk
from students)

select * from cte
where rnk=1
-----------------------------

Q : Return most recent slaes date from each sales rep + attempt to add on the sales (we can do with join and group by approach or window function)

Ans : with cte as (select sales_repname,max(date) as most_recentsales 
		from sales
		group by sales_repname)
		
		select rd.sales_repname,rd.most_recentsales,s.slaes 
		from rd left join sales s  on s.sales_repname = rd.sales_repname
		and rd.most_recentsales = s.date
		
approcah 2 :

select * from (
select sales_repname,date,sales , 
			 row_number() over (partition by sales_repname order by date desc) as rnk
			 from sales ) rn
			 where rnk =1;
			 
-----------------------------------
Q :Create a report of students with their heighest grade of sem as well as which class it was in ?

Tbale : id,student_name,top_grade,class_name

ans :
select * from 
(select id,student_name,class_name,
dense_rank() over(partition by student_name order by top_grade desc ) as rnk
from students)

where rnk=1 -- top grade if no top grade then ignore this line


Approach 2 group by + join 


with cte as ( selcet s.id,s.student_name,max(sg.final_grade) as top_grade

	from students s join student_grades sg on s.id=sg.student_id
	group by s.id,s.student_name 
	order by s.id)
	
	select cte.id,cte.student_name,cte.top_grade,sg.class_name
	from cte join student_grades sg on cte.top_grade=sg.final_grade ;
	
------------------------------
Pivoting - this transforms your data from  rows into columns to summarize ur data
 . this can be done using case statemts
 . pivot keyword is available in some RDBM'S like SQL Server and Oracle
 
Q : 	create a summary table of categories and pizza types

select category,
	sum(case when crust_type = 'Standard Crust' then 1 else 0 end) as Standard_Crust,
	sum(case when crust_type = 'Thin Crust' then 1 else 0 end) as thin_Crust,
	sum(case when crust_type = 'glutin_Free Crust' then 1 else 0 end ) as glutin_free_Crust	
	from pizza_table
	group By cateory;
	
	
	
Q: Can u help us to create a summary table that shows the average grade of each department and garde level

sol:

select * from students;
select * from student_grades;

select sg.department,
	RoundAvg(case when s.grade_level = 9 then sg.final_grade else ))as asccociate ,
	RoundAvg(case when s.grade_level = 10 then sg.final_grade else )) as senior,
	Round9Avg(case when s.grade_level = 11 then sg.final_grade else ))as lead,
	Round(Avg(case when s.grade_level = 12 then sg.final_grade else ) )as pricipal
	from  studenst s join student_grades sg on s.id=sg.student_id
	where sg.department is not null
	group by sg.department
	order by sg.department;
	
--------------------------------------------
Rolling calculations including subtotals,cummulative sums and moving averages allow you to perform calculations across rows of data.

Q: Claculate the sales subtotal for each customer on each date and including sub totals

Ans : select customer_name,order_date,sum(price) as total_Sales
	from pizza_orders
	group by customer_name,order_date  WITH ROLLUP;
	
Q: Calculate the sum of cummulative sales over time

Ans :  (

with cte as 
(select order_date,sum(price) as total_Sales
		from pizza_orders 
		group by order_date 
		order by order date)
		
		select order_date,sum(total_Sales) over (order by order_date) as CummulativeSum
		from cte 
		
		
Q: Calculate 3 years of hapiness moving average of happiness score for each country

Sol :

-- View Hapiness score for each country, sort by country and year

select country,year,hapiness_score from hapiness_scores
order by country,year;


-- create a basic row number window function
 		
select country,year,hapiness_score,
 ROW_NUMBER()  over (partition by country order by year ) as row_number
  from hapiness_scores
order by country,year	;

--- update window function to moving average column 


select country,year,hapiness_score,
	ROUND(Avg(hapiness_score)  over (partition by country order by year 
	ROWS BETWEEN 2 PRECENDING and CURRENT ROW ) ,3)as row_number
  from hapiness_scores
order by country,year;

Q: Moving Avrage of 6 months


sol : select * from orders
	 select * from products
	 
	with cte as ( select year(o.order_date) as Year month(o.order_date) as Month,Sum(o.units * p.unit_price) as total_price
	  from orders o join products p 
	  on o.product_id=p.product_id
	  group by month(o.order_date),Year(o.order_date)
	  order  by month(o.order_date),Year(o.order_date))
	  
	  select *, sum(total_price) over (order by year,month) as cum_sales
	   Round(Avg(total_price) over(order by year,month ROWS BETWEEN 5 PRECENDING and CURRENT ROW ),2) as Moving_6_Months_Avg

	  from cte
	  
------------------
Imputing Null values

- Hard coded,Avg of a column , Prior Value or Smoothed vales (Two window functions)


with RECURSIVE my_dates(dt) AS (Select '2024-11-01' 
									UINON ALL
									SELECT dt + Interval 1 DAY
									from my_dates
									where dt < '2024-11-06')
				select md.dt,sp.price from my_dates dt left join Stock_prices sp 
					on md.dt=sp.date;
					
-- to update NULL's and adding avg's in place of nulls

with RECURSIVE my_dates(dt) AS (Select '2024-11-01' 
									UINON ALL
									SELECT dt + Interval 1 DAY
									from my_dates
									where dt < '2024-11-06')
	sp  as(select md.dt,sp.price from my_dates dt left join Stock_prices sp 
					on md.dt=sp.date )
					
					select dt,price ,
					collase(price,600) as Update_pr_600,
					collase(price,Round((select avg(price) from sp ),2)) as updated_price_avg,
					collase(price,LAG(price) over()) as updated_price_prior,
					collase(price, Round((LAG(price) over()+LEAD(price) over())/2,2)) as updated_price_smooth			
					
				from sp
					


------------------------------------
Q: Calculate each user's average session time, where a session is defined as the time difference between a page_load and a page_exit. 
Assume each user has only one session per day. If there are multiple page_load or page_exit events on the same day, 
use only the latest page_load and the earliest page_exit. Only consider sessions where the page_load occurs
 before the page_exit on the same day. Output the user_id and their average session time.

soln :
	with loads as (select user_id,date(timestamp) as day ,
	max(timestamp) as load_time 
	from facebook_web_log
	where action ='page_load'
	group by user_id,date(timestamp)
	),
	exits as (select user_id,date(timestamp) as day ,
	min(timestamp) as exit_time 
	from facebook_web_log
	where action ='page_exit'
	group by user_id,date(timestamp)
	),
	sessions as (
	select l.user_id,l.load_time,e.exit_time,
	timestampdiff(second,l.load_time,e.exit_time) as session_duration
	from loads l join exits e on l.user_id=e.user_id  ) 
	select user_id,
	avg(session_duration) as avg_session_duration 
	from sessions
	group by user_id;
	
----------------------------
Q: Write a query to get the list of managers whose salary is less than twice the average salary of employees reporting to them.
 For these managers, output their ID, salary and the average salary of employees reporting to them.
 
 Soln:
 
	with cte as (select m.manager_empl_id as manager_id,avg(e.salary) as avg_salary
from map_employee_hierarchy m join dim_employee e
on e.empl_id=m.empl_id 
group by m.manager_empl_id)

select c.manager_id,c.avg_salary,e.salary as salary
from cte c join dim_employee e 
on c.manager_id=e.empl_id
where e.salary < 2 * c.avg_salary

-----------------
Q : Find the percentage of shipable orders.
Consider an order is shipable if the customer's address is known.

soln : 
	select avg( CASE WHEN address is not null THEN 1 ELSE 0 END ) * 100 as p_shipable
	from  orders o join customers c 
	on o.cust_id = c.id
----------------------
Q : Identify returning active users by finding users who made a second purchase within 1 to 7 days after their first purchase. 
Ignore same-day purchases. Output a list of these user_ids.

Soln : 	with cte as (select User_id,created_at,
	lead(created_at) over(partition by user_id order by created_at) as np,
	ROW_Number() over (partition by user_id order bu created_at) as rn
	from amazon_trnsactions )
	
	select User_id from cte 
	where rn=1 and DATEDIFF(np,created_at) BETWEEN 1 AND 7;
----------------------------------
Note : when u run a query it run's subquery then it run the Main query
Q: 	list of products most to least expensive along with difference
 soln : select product_id,product_name, unit_price,
	(select avg(unit_price) from products) as avg_price ,
	unit_price - (select avg(unit_price) from products) as diff_avg_price
	from products
	order by unit_price DESC;
	
-------------------------
- If your data need to show unique then use "UNION ALL" for duplicates use "UNION"

- The Correlated subquery is which refernce an outside of table and can't stand alone and this will
 be slow in RDBMS to run faster convert into INNER JOIN

Q: get the hapiness_score of country that exists in inflation_rate table
soln: 
  select * from hapiness_scores h 
	 where exists (select i.country_name 
	 from inflation_rate i 
	 where i.country = h.country);
-------------------------------------
Q: return all the products where unit price is less that the vicky's

soln : select * from products
	where unit_price < ALL(select unit_price from products where factory = "vicky's");
	
-------------------------

CTE - common table expression - Readability,reusability, start with "with" keyword ,RECURSIVE (call again and again)


RECURSIVE CTE(works for hierarical data ) -	WITH RECURSIVE cte_name as (
						
						select ..
						UNION ALL 
						select ..
						from cte_name
						)
						
						select * from CTE
Q:  returning daily stock prices includeing dates with missing prices
 
soln : with RECURSIVE my_dates(dt) as (
		 select '2024-01-01'
		 UNION ALL
		 select dt + Interval 1 DAY
		 from my_dates
		 where dt < '2024-01-06')
		 
		 select md.my_dates,sp.price 
		 from  my_dates md join Stock_prices sp
		 on md.dt= sp.date;
		 
------------
Q: return the reporting chain for employee example : kk>pandian>gautham >raghav

soln : with RECURSIVE emp_h as (
		 select emp_id,emp_name,manager_id, emp_name as heirarchy
		 from employee
		 
		 where manager_id is null --get's kk
		 
		 UNION ALL
		 
		 select e.emp_id,e.emp_name,e.manager_id,
		 CONCAT(eh.heirarchy,'>',e.emp_name) as hierarchy
		  from employee e join emp_h eh 
		  on e.emp_id = eh.emp_id)
		  
		  select emp_id,emp_name,manager_id,heirarchy
		  from emp_h 
		  order by emp_id;
---------------------------
Note : Subquery and CTE are only while excuting query
        Temporary Tables are exists for a session and Views are continued until modified or dropped

-- create VIEW my_view as and  create Temporary table my_temp as 		
		  
--------------------------------------
Q: give name and second activity and if there no 2nd recent activity place NO

with cte as (
select name,activity ,
row_number() over(partition by name order by ActivityDate desc ) as rn
from activities)       

select name,activity as second_recent_activity

from cte where rn=2

UNION 


select name, 'No' as second_recent_activity
from cte 
group by name
having count(*) =1;

-----------------------------------------------------
Q: i have given list of players and sports they play i need a player list either he play cricket not basketball
    or basket ball not cricket need a sql query
 
 select player_name from sports  where sport = 'cricket'
 
 EXCEPT
 
 select player_name from sports  where sport = 'basketball'
 
 union 
 
 select player_name from sports  where sport = 'basketball'
 
 EXCEPT
 
 select player_name from sports  where sport = 'cricket'
 
 
 Another approach :
 
 select player from sports 
 where sport in ('cricket','basketball') 
group by name
having count(distinct sport) = 1;


 ----------------------------------------------------
 
 -- To find missing values in both tables we can use (UNION Approach or Full Outer JOIN)
 
 select COALESCE(t1.val,t2.val) as missing
 
 from tbl1 t1 full outer join tbl2 t2 on t1.val=t2.val
 where t1.val is null or t2.val is null
 -------------------------
Q: Write a query to to Calculate the retension rate of users on monthly basis.

Soln :

	With first_m as (
	select  user_id,
	DATE_FORMAT(MIN(ctivity_date),'%y-%m') as f_active_mon 
	from
	user_activity
	group by user_id),
	
	monthly_retension as (
	select
	f.f_active_mon,
	DATE_FORMAT(m.activity_date,'%y-%m') as active_mon,
	count(distinct m.user_id) as retension_users
		from 
		user_activity m
		join first_m f 
		
		on f.user_id = m.user_id
		group by
		f.f_active_mon,DATE_FORMAT(MIN(ctivity_date),'%y-%m') ),
		
		monthly_chorent as (
		select f_active_mon,
		count(distinct user_id) as chorent_size
		from
		first_m 
		group by f_active_mon)
		
		select 
		
	mr.active_mon,
	mr.f_active_mon,
	mr.retension_users,
	mc.chorent_size,
	Round((mr.retension_users)/(mc.chorent_size)*100,2) as retension_rate
	from monthly_retension mr join monthly_chorent mc 
	on mr.f_active_mon=mc.f_active_mon
	order by mr.f_active_mon,mr.active_mon
	
---------------------------------------------------

Q: Write a sql query to find all active businesses.

Soln : 	
	with cte as (select *, avg(occurance) over (partition by event_type ) as avg_acc
          from events)
		  
		  select * from cte 
		  where occurance > avg_acc
		  group by buss_id
		  having count(event_type) > 1
---------------------------------------------

Q: Write a sql to find cummulative revenue by month for each product category in a sales table.

Soln : 	
	with cte as (
	select 
	product_category,
	sum(rev) as montly_rev,
	DATE_FORMAT(sales_date,'%y-%m') as month
	
	from sales 
	group by product_category
	)
	select 
	product_category,
	month,
	montly_rev,	
	sum(montly_rev) over (partition by product_category order by month) as cum_sales
	from cte 
	order by product_category,month;
	
------------------------------------------------
--Fabric Topics 


lake House
Note Book
Event Stream
WearHouse
Detla Table / Delta Lake
Security
TRIGGERS
Mirroring Data
Fabric IQ 
Ontology
------------------------------------------------------
1. Lakehouse
Interview Question:

"A client has raw JSON, CSV, APIs, and semi-structured logs. Where will you store them?"

Strong Answer:

I would use Lakehouse because it supports both structured and unstructured data.
Bronze layer stores raw ingestion, Silver layer stores cleansed/transformed data, Gold layer stores business-ready curated datasets.

Real scenario:
IoT logs
SAP files
CRM exports
Why?

Because Lakehouse combines data lake flexibility with SQL analytics.

2. Warehouse
Scenario:

"Finance team wants high-performance reporting on clean relational data."

Answer:

I’d use Fabric Warehouse because it’s optimized for SQL workloads, star schemas, and BI reporting. Unlike Lakehouse, it’s best for structured data and dimensional modeling.

Real example:

FactSales, DimCustomer, DimDate

Best for:

Power BI
Reporting
Adhoc SQL
3. Difference between Lakehouse and Warehouse (Very Important)



Feature	   		Lakehouse					Warehouse
Data type		Structured + Unstructured	Structured only
Storage	Files 	(Parquet/Delta)	        	Tables
Flexibility		High						Medium
Performance		Good						Better for SQL
Use case		Data engineering + ML		BI + Reporting
Best interview answer:

If data is raw, large-scale, and multi-format, I choose Lakehouse. If data is curated and reporting-focused, I choose Warehouse.

4. Notebook
Scenario:

"Need complex transformations using Python?"

Answer:

I use Notebooks for advanced transformations, exploratory analysis, and machine learning. For example, if I need custom Pandas logic before loading into Gold layer.

Use cases:

PySpark
ML
Data profiling

5. Eventstream
Scenario:

"How do you process real-time sensor data?"

Answer:

Eventstream helps ingest streaming data in real time from sources like Kafka, IoT, or CDC systems. I can route it to Lakehouse or KQL DB for near real-time analytics.

Example:
Bank fraud detection.

6. Eventhouse
Scenario:

"Client wants log analytics over billions of events."

Answer:

Eventhouse is optimized for time-series and event analytics using KQL. It is better than Warehouse for telemetry, clickstream, and logs.

Example:
Website clickstream analysis.

7. Delta Table / Delta Lake
Scenario:

"How do you manage versioning and ACID (Atomicity, Consistency, Isolation, and Durability) in your data lake?"

Answer:

Fabric uses Delta Lake format underneath Lakehouse. Delta tables provide ACID transactions, schema evolution, time travel, and incremental updates.

Key point:

Delta is the backbone of Fabric storage.

8. Security / RLS in Fabric
Scenario:

"Sales managers should see only their region’s data."

Answer:

I implement Row-Level Security in semantic models using DAX filters. Fabric also supports workspace roles, item permissions, and OneLake security.

Example:
South region manager sees only South sales.

9. Triggers
Scenario:

"How do you automate pipelines?"

Answer:

Fabric pipelines support schedule triggers, event triggers, and manual triggers.

Examples:

Daily ETL at 2 AM
Trigger after file arrives
Trigger after notebook completion

Good answer:

I prefer event-based triggers for real-time ingestion.

10. Mirroring Data
Scenario:

"Client has Snowflake or Azure SQL Database data and wants near real-time Fabric analytics without ETL."

Answer:

I use Mirroring to replicate source system data into OneLake with minimal latency. This avoids building custom ingestion pipelines.

Benefit:

Low maintenance
Near real-time

11. Fabric IQ
Scenario:

"Business users want natural language insights."

Answer:

Fabric IQ enables AI-powered data interaction where users can ask questions in natural language, generate insights, summaries, and data explanations.

Example:
“Show me top 5 products by revenue.”

12. Ontology

This is advanced and very valuable in Big 4 interviews.

Scenario:

"How do you standardize business meaning across reports?"

Answer:

Ontology defines business concepts and relationships. For example, ‘Customer’, ‘Revenue’, and ‘Churn’ should mean the same across all reports. It improves semantic consistency.

Think:
Business glossary + relationships.

Practical End-to-End Scenario (Big 4 style)

If they ask:

"Design an insurance analytics solution in Fabric."

You can answer:

Source systems like policy data and claim logs will be mirrored into OneLake. Raw data lands in Lakehouse Bronze. Notebook transforms into Silver and Gold Delta tables. Warehouse is built for dimensional modeling. Power BI semantic model applies RLS. Eventstream handles live claims events. Eventhouse stores claim logs for KQL analysis. Pipelines with triggers automate refreshes.

This answer shows architecture thinking.

Big 4 Trick Questions
Q: Why not Warehouse directly?

Answer:

Because raw data needs cleaning, schema evolution, and flexibility first.

Q: Why Delta instead of Parquet?

Answer:

Delta gives ACID, versioning, and upserts.

Q: When Eventhouse over Warehouse?

Answer:

High-volume event/log analytics.

Q: Notebook vs Dataflow?

Answer:

Notebook for complex/custom code. Dataflow for low-code transformations.

Q: ACID Transactions

Sol:

-- Atomicity - If any part of a transaction fails, the entire transaction is aborted.
-- Consistency - Ensures the database moves from one valid state to another. All defined rules, and cascades are strictly followed before and after the transaction.
-- Isolation - Allows multiple transactions to occur concurrently without interfering with one another.
-- Durability - Guarantees that once a transaction is successfully completed, its changes are permanently recorded in the DB.

- Slowly Chaging Dimensions

SCD Type 1: Overwrite

 When a dimension value changes, the old value is directly overwritten in the database with the new value. No historical tracking is retained.
 
 eg : name spelling mistakes,
 
 SCD Type 2: Add New Row
 
 Instead of overwriting, a new row is created for the updated information.
 
 eg : analyzing how a customer's purchasing habits change after they move to a new city
 
-- CALCULATE: The most powerful function in DAX, it alters filter context. 
 It is highly optimized, but overusing it on complex logic slows the Formula Engine.
 
 -- ALL: Use ALL to clear existing filters and compute percentages of totals.
  Example: Sales % = DIVIDE(SUM(Sales[Amount]), CALCULATE(SUM(Sales[Amount]), ALL(Customer))).
  
-- ALLEXCEPT: removes all context filters from a table, except for the specific columns you choose to preserve.
 
 Example : TotalSales = CALCULATE(
    SUM(Sales[Amount]), 
    ALLEXCEPT(Sales, Sales[Region]))
 
 
	
	


