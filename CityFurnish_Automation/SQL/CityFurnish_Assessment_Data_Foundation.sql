create table customers_raw (
    customer_id varchar(50),
    city varchar(100),
    signup_date varchar(50),
    channel varchar(100));

create table rentals_raw (
    rental_id varchar(50),
    customer_id varchar(50),
    product_category varchar(100),
    start_date varchar(50),
    end_date varchar(50),
    monthly_rent varchar(50),
    status varchar(50));

create table payments_raw (
    payment_id varchar(50),
    rental_id varchar(50),
    payment_date varchar(50),
    amount varchar(50),
    status varchar(50));

--Verify the Tables are empty
select count(*) from customers_raw;
select count(*) from rentals_raw;
select count(*) from payments_raw;

--Importing Datasets

--Importing Customer Data
if not exists (select 1 from customers_raw)
begin
    bulk insert customers_raw
    from 'c:\users\user\downloads\customers.txt'
    with (
        format = 'csv',
        firstrow = 2,
        fieldterminator = ',',
        rowterminator = '0x0d0a');
end;

--Importing Rentals Data
if not exists (select 1 from rentals_raw)
begin
    bulk insert rentals_raw
    from 'c:\users\user\downloads\rentals.txt'
    with (
        format = 'csv',
        firstrow = 2,
        fieldterminator = ',',
        rowterminator = '0x0d0a');
end;

--Importing Payments Data
if not exists (select 1 from payments_raw)
begin
    bulk insert payments_raw
    from 'c:\users\user\downloads\payments.txt'
    with (
        format = 'csv',
        firstrow = 2,
        fieldterminator = ',',
        rowterminator = '0x0d0a');
end;


--Verify Imported Row Counts
select 'customers_raw' as table_name,
       count(*) as total_rows
from customers_raw

union all

select 'rentals_raw', count(*)
from rentals_raw

union all

select 'payments_raw', count(*)
from payments_raw;

--Verifying hidden Characters

--Checking whether the payment statuses were imported correctly.
select
    status,
    len(status) as character_length,
    ascii(right(status, 1)) as last_character,
    count(*) as total
from payments_raw
group by status;


--First 10 records from each table
select top 10 * from customers_raw;

select top 10 * from rentals_raw;

select top 10 * from payments_raw;


--Identifying Unique values
select distinct city
from customers_raw;

select distinct channel
from customers_raw;

select distinct product_category
from rentals_raw;

select distinct status
from rentals_raw;

select distinct status
from payments_raw;

--Customer distribution by city
select
    city,
    count(*) as total_customers
from customers_raw
group by city
order by total_customers desc;

--Customer Distribution by channels
select
    channel,
    count(*) as total_customers
from customers_raw
group by channel
order by total_customers desc;

--Rental Distribution by Product Category
select
    product_category,
    count(*) as total_rentals
from rentals_raw
group by product_category
order by total_rentals desc;

--Rental Status
select
    status,
    count(*) as total_rentals
from rentals_raw
group by status;

--Payment Distribution Status
select
    status,
    count(*) as total_payments
from payments_raw
group by status;

--Checking Dataset date ranges

--Customer
select
    min(try_cast(signup_date as date)) as earliest_signup,
    max(try_cast(signup_date as date)) as latest_signup
from customers_raw;

--Rentals
select
    min(try_cast(start_date as date)) as earliest_start,
    max(try_cast(start_date as date)) as latest_start,
    min(try_cast(nullif(end_date, '') as date)) as earliest_end,
    max(try_cast(nullif(end_date, '') as date)) as latest_end
from rentals_raw;

--Payments
select
    min(try_cast(payment_date as date)) as earliest_payment,
    max(try_cast(payment_date as date)) as latest_payment
from payments_raw;

--Checking missing Values in Customers Data
select
    sum(case when customer_id is null or trim(customer_id) = ''
        then 1 else 0 end) as missing_customer_id,

    sum(case when city is null or trim(city) = ''
        then 1 else 0 end) as missing_city,

    sum(case when signup_date is null or trim(signup_date) = ''
        then 1 else 0 end) as missing_signup_date,

    sum(case when channel is null or trim(channel) = ''
        then 1 else 0 end) as missing_channel

from customers_raw;

--Rentals
select
    sum(case when rental_id is null or trim(rental_id) = ''
        then 1 else 0 end) as missing_rental_id,

    sum(case when customer_id is null or trim(customer_id) = ''
        then 1 else 0 end) as missing_customer_id,

    sum(case when product_category is null or trim(product_category) = ''
        then 1 else 0 end) as missing_category,

    sum(case when start_date is null or trim(start_date) = ''
        then 1 else 0 end) as missing_start_date,

    sum(case when end_date is null or trim(end_date) = ''
        then 1 else 0 end) as missing_end_date,

    sum(case when monthly_rent is null or trim(monthly_rent) = ''
        then 1 else 0 end) as missing_monthly_rent,

    sum(case when status is null or trim(status) = ''
        then 1 else 0 end) as missing_status

from rentals_raw;

--Payments
select
    sum(case when payment_id is null or trim(payment_id) = ''
        then 1 else 0 end) as missing_payment_id,

    sum(case when rental_id is null or trim(rental_id) = ''
        then 1 else 0 end) as missing_rental_id,

    sum(case when payment_date is null or trim(payment_date) = ''
        then 1 else 0 end) as missing_payment_date,

    sum(case when amount is null or trim(amount) = ''
        then 1 else 0 end) as missing_amount,

    sum(case when status is null or trim(status) = ''
        then 1 else 0 end) as missing_status

from payments_raw;

--Checking Missing Rental end dates
select *
from rentals_raw
where end_date is null
   or trim(end_date) = '';


--Checking missing end dates status
select
    status,
    count(*) as missing_end_dates
from rentals_raw
where end_date is null
   or trim(end_date) = ''
group by status;

--Caluclating missing vlaue percentage
select
    count(*) as total_rentals,

    sum(case when end_date is null or trim(end_date) = ''
        then 1 else 0 end) as missing_end_dates,

    round(
        100.0 * sum(case
            when end_date is null or trim(end_date) = ''
            then 1 else 0 end) / count(*), 2
    ) as missing_percentage
from rentals_raw;

--Checking Duplicate Customers IDs
select customer_id,
       count(*) as duplicate_count
from customers_raw
group by customer_id
having count(*) > 1;

--For Rentals IDs
select rental_id,
       count(*) as duplicate_count
from rentals_raw
group by rental_id
having count(*) > 1;

--For Payments IDs
select payment_id,
       count(*) as duplicate_count
from payments_raw
group by payment_id
having count(*) > 1;

--Checking Duplicate Payments transactions
select rental_id,
       payment_date,
       amount,
       status,
       count(*) as duplicate_count
from payments_raw
group by rental_id, payment_date, amount, status
having count(*) > 1;

--Customers with identical attributes
select city,
       signup_date,
       channel,
       count(*) as customer_count
from customers_raw
group by city, signup_date, channel
having count(*) > 1;

--verify total rows and unique ids
select 'customers' as table_name,
       count(*) as total_rows,
       count(distinct customer_id) as unique_ids
from customers_raw

union all

select 'rentals',
       count(*),
       count(distinct rental_id)
from rentals_raw

union all

select 'payments',
       count(*),
       count(distinct payment_id)
from payments_raw;

--Validate Customer Data Types
select *
from customers_raw
where try_cast(nullif(trim(customer_id), '') as int) is null
   or try_cast(nullif(trim(signup_date), '') as date) is null;

--Validate Rentals Data Types
select *
from rentals_raw
where try_cast(nullif(trim(rental_id), '') as int) is null
   or try_cast(nullif(trim(customer_id), '') as int) is null
   or try_cast(nullif(trim(start_date), '') as date) is null
   or try_cast(nullif(trim(monthly_rent), '') as decimal(12,2)) is null;

--Validate Rentals end dates
select *
from rentals_raw
where end_date is not null
  and trim(end_date) <> ''
  and try_cast(end_date as date) is null;

--Validate Payments Data Types
select *
from payments_raw
where try_cast(nullif(trim(payment_id), '') as int) is null
   or try_cast(nullif(trim(rental_id), '') as int) is null
   or try_cast(nullif(trim(payment_date), '') as date) is null
   or try_cast(nullif(trim(amount), '') as decimal(12,2)) is null;

--Data Cleaning and Transformation

--Creating Cleaned tables
--Cleaned Customer Table
select
    cast(customer_id as int) as customer_id,
    trim(city) as city,
    cast(signup_date as date) as signup_date,
    trim(replace(replace(channel, char(13), ''), char(10), '')) as channel
into customers
from customers_raw;

--Cleaned Rental Table
select
    cast(rental_id as int) as rental_id,
    cast(customer_id as int) as customer_id,
    trim(product_category) as product_category,
    cast(start_date as date) as start_date,
    cast(nullif(trim(end_date), '') as date) as end_date,
    cast(monthly_rent as decimal(12,2)) as monthly_rent,
    lower(trim(replace(replace(status, char(13), ''), char(10), ''))) as status
into rentals
from rentals_raw;

--Cleaned Payments Table
select
    cast(payment_id as int) as payment_id,
    cast(rental_id as int) as rental_id,
    cast(payment_date as date) as payment_date,
    cast(amount as decimal(12,2)) as amount,
    lower(trim(replace(replace(status, char(13), ''), char(10), ''))) as status
into payments
from payments_raw;

--View Cleaned Tables
select top 10 * from customers;

select top 10 * from rentals;

select top 10 * from payments;

--Verifying Data Types
select
    table_name,
    column_name,
    data_type
from information_schema.columns
where table_schema = 'dbo'
  and table_name in ('customers', 'rentals', 'payments')
order by table_name, ordinal_position;

--Verifying Final row counts
select 'customers' as table_name,
       count(*) as total_rows
from customers

union all

select 'rentals', count(*)
from rentals

union all

select 'payments', count(*)
from payments;

--Verifying Missing Rental end dates
select count(*) as missing_end_dates
from rentals
where end_date is null;

--Primary and Foreign Keys

--Making Primary Key columns NOT NULL
alter table customers
alter column customer_id int not null;

alter table rentals
alter column rental_id int not null;

alter table payments
alter column payment_id int not null;

--Creating Primary Keys

--Customers
alter table customers
add constraint pk_customers
primary key (customer_id);

--Rentals
alter table rentals
add constraint pk_rentals
primary key (rental_id);

--Payments
alter table payments
add constraint pk_payments
primary key (payment_id);

--checking foreign key relationships
select r.*
from rentals r
left join customers c
on r.customer_id = c.customer_id
where c.customer_id is null;

select p.*
from payments p
left join rentals r
on p.rental_id = r.rental_id
where r.rental_id is null;

--Making Foreign keys NOT NULL
alter table rentals
alter column customer_id int not null;

alter table payments
alter column rental_id int not null;

--Creating Foreign Keys

--connecting rentals with customers
alter table rentals
add constraint fk_rentals_customers
foreign key (customer_id)
references customers(customer_id);

--connect payments with rentals
alter table payments
add constraint fk_payments_rentals
foreign key (rental_id)
references rentals(rental_id);

--Verify Constraints
select
    table_name,
    constraint_name,
    constraint_type
from information_schema.table_constraints
where table_schema = 'dbo'
  and table_name in ('customers', 'rentals', 'payments')
order by table_name;

--Checking Rental Status distribution
select status,
       count(*) as total_rentals
from rentals
group by status;

--Checking invalid rental status
select *
from rentals
where status not in ('active', 'closed')
   or status is null;

--Checking Payment Status Distribution
select status,
       count(*) as total_payments
from payments
group by status;

--Checking Invalid Paymens Status
select *
from payments
where status not in ('success', 'failed')
   or status is null;

--Checking active rentals with end dates
select *
from rentals
where status = 'active'
  and end_date is not null;

--Checking Closed Rentals with end dates
select *
from rentals
where status = 'closed'
  and end_date is null;

  --ADD check constraints
alter table rentals
alter column status varchar(50) not null;

alter table payments
alter column status varchar(50) not null;

alter table rentals
add constraint chk_rental_status
check (status in ('active', 'closed'));

alter table payments
add constraint chk_payment_status
check (status in ('success', 'failed'));

--verifying that hidden characters are removed
select
    status,
    len(status) as character_length,
    ascii(right(status, 1)) as last_character,
    count(*) as total
from payments
group by status;

--Orphan record validation

--Rentals without Customers
select r.*
from rentals r
left join customers c
on r.customer_id = c.customer_id
where c.customer_id is null;

--Payments without Rentals
select p.*
from payments p
left join rentals r
on p.rental_id = r.rental_id
where r.rental_id is null;

--Customers without Rental Contracts
select c.*
from customers c
left join rentals r
on c.customer_id = r.customer_id
where r.rental_id is null;

--Rentals without Payments
select r.*
from rentals r
left join payments p
on r.rental_id = p.rental_id
where p.payment_id is null;


--Amount Validation

--Negative or zero rental amounts
select *
from rentals
where monthly_rent <= 0;

--Negative or zero payments amounts
select *
from payments
where amount <= 0;

--Payment amount mismatches
select
    p.payment_id,
    p.rental_id,
    p.amount,
    r.monthly_rent,
    p.amount - r.monthly_rent as difference
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where p.amount <> r.monthly_rent;

--Minimum,Maximum and Average Rental amount
select
    min(monthly_rent) as minimum_rent,
    max(monthly_rent) as maximum_rent,
    round(avg(monthly_rent), 2) as average_rent
from rentals;

--Minimum,Maximum and Average Payment amounts
select
    min(amount) as minimum_payment,
    max(amount) as maximum_payment,
    round(avg(amount), 2) as average_payment
from payments;

--Data Validation

--Rentals started before Customer signup
select
    r.rental_id,
    c.customer_id,
    c.signup_date,
    r.start_date
from rentals r
inner join customers c
on r.customer_id = c.customer_id
where r.start_date < c.signup_date;

--Rentals ended before starting
select *
from rentals
where end_date is not null
and end_date < start_date;

--Payments made before rental start
select
    p.payment_id,
    r.rental_id,
    r.start_date,
    p.payment_date
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where p.payment_date < r.start_date;

--Post-Closure payment Analysis
select
    p.payment_id,
    p.rental_id,
    r.start_date,
    r.end_date,
    p.payment_date,
    p.amount,
    p.status,
    datediff(day, r.end_date, p.payment_date)
        as days_after_closure
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where r.end_date is not null
and p.payment_date > r.end_date
order by days_after_closure desc;

--Count affected payments and rentals
select
    count(*) as affected_payments,
    count(distinct p.rental_id) as affected_rentals
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where r.end_date is not null
and p.payment_date > r.end_date;

--Categorizing affected payments by status
select
    p.status,
    count(*) as total_payments,
    sum(p.amount) as total_amount
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where r.end_date is not null
and p.payment_date > r.end_date
group by p.status;

--Identify Payments more than 30 days after closure
select
    p.payment_id,
    p.rental_id,
    r.end_date,
    p.payment_date,
    p.amount,
    p.status,
    datediff(day, r.end_date, p.payment_date)
        as days_after_closure
from payments p
inner join rentals r
on p.rental_id = r.rental_id
where datediff(day, r.end_date, p.payment_date) > 30;

--Calculating the percentage of affected percentage
select
    count(*) as post_closure_payments,

    round(
        count(*) * 100.0 /
        (select count(*) from payments), 2
    ) as affected_percentage

from payments p
inner join rentals r
on p.rental_id = r.rental_id
where p.payment_date > r.end_date;

--Advanced Data Validation

--Identifying multiple payments in the same month
with monthly_payments as (
    select *,
        count(*) over (
            partition by rental_id,
                         year(payment_date),
                         month(payment_date)
        ) as payment_count
    from payments
)
select *
from monthly_payments
where payment_count > 1;

--Identifying affected rental-month combination
select
    rental_id,
    year(payment_date) as payment_year,
    month(payment_date) as payment_month,
    count(*) as total_payments
from payments
group by rental_id,
         year(payment_date),
         month(payment_date)
having count(*) > 1;

--Counting affected rental contracts
with monthly_payments as (
    select *,
        count(*) over (
            partition by rental_id,
                         year(payment_date),
                         month(payment_date)
        ) as payment_count
    from payments
)
select count(distinct rental_id) as affected_rentals
from monthly_payments
where payment_count > 1;

--Calculate intervals between Payments using LAG()
with payment_intervals as (
    select
        payment_id,
        rental_id,
        payment_date,
        lag(payment_date) over (
            partition by rental_id
            order by payment_date, payment_id
        ) as previous_payment
    from payments)
select
    payment_id,
    rental_id,
    payment_date,
    previous_payment,
    datediff(day, previous_payment, payment_date)
        as payment_interval
from payment_intervals
where previous_payment is not null;

--Finding Maximum and Minimum payment intervals
with payment_intervals as (
    select
        rental_id,
        payment_date,
        lag(payment_date) over (
            partition by rental_id
            order by payment_date, payment_id
        ) as previous_payment
    from payments
    )
select
    min(datediff(day, previous_payment, payment_date))
        as minimum_interval,
    max(datediff(day, previous_payment, payment_date))
        as maximum_interval
from payment_intervals
where previous_payment is not null;

--Creating Master View Analysis

--This view will be useful for:
--Revenue analysis.
--Customer retention analysis.
--Payment failure analysis.
--Power BI dashboards.
--Data-quality monitoring.

go
create or alter view dbo.vw_cityfurnish_analysis as
select
    p.payment_id,
    r.rental_id,
    c.customer_id,
    c.city,
    c.channel,
    c.signup_date,
    r.product_category,
    r.start_date,
    r.end_date,
    r.monthly_rent,
    r.status as rental_status,
    p.payment_date,
    p.amount,
    p.status as payment_status,
    case
        when p.payment_date > r.end_date
        then 1
        else 0
    end as post_closure_flag,
    case
        when p.payment_date > r.end_date
        then datediff(day, r.end_date, p.payment_date)
        else 0
    end as days_after_closure,
    case
        when count(*) over (
            partition by p.rental_id,
                         year(p.payment_date),
                         month(p.payment_date)
        ) > 1
        then 1
        else 0
    end as multiple_monthly_payment_flag
from payments p
inner join rentals r
on p.rental_id = r.rental_id
inner join customers c
on r.customer_id = c.customer_id;
go

--view the combined data
select top 10 *
from vw_cityfurnish_analysis;

--Verify total records and unique IDs
select
    count(*) as total_records,
    count(distinct payment_id) as unique_payments,
    count(distinct rental_id) as unique_rentals,
    count(distinct customer_id) as unique_customers
from vw_cityfurnish_analysis;

--Verfying Data Quality Flags
select
    sum(post_closure_flag) as post_closure_payments,
    sum(multiple_monthly_payment_flag)
        as multiple_monthly_payments
from vw_cityfurnish_analysis;

--Verfying Amount reconciliation after joining
select sum(amount) as original_amount
from payments;
select sum(amount) as joined_amount
from vw_cityfurnish_analysis;

--Financial Reconciliation

--Calculating total amount by payment status
select
    status,
    count(*) as total_transactions,
    sum(amount) as total_amount
from payments
group by status;

--Caluclating Financial metrics
select
    sum(case
        when status = 'success'
        then amount else 0
    end) as collected_revenue,
    sum(case
        when status = 'failed'
        then amount else 0
    end) as failed_payment_amount,
    sum(amount) as total_attempted_amount,
    round(
        100.0 * sum(case
            when status = 'success'
            then 1 else 0
        end) / count(*), 2
    ) as success_rate
from payments;

--Comparing Raw,Cleaned and joined Amounts
select
    'raw payments' as dataset,
    count(*) as total_records,
    sum(cast(amount as decimal(12,2))) as total_amount
from payments_raw
union all
select
    'cleaned payments',
    count(*),
    sum(amount)
from payments
union all
select
    'master view',
    count(*),
    sum(amount)
from vw_cityfurnish_analysis;

--Caluclating the Financial impact of post-closure payments
select
    sum(case
        when payment_status = 'success'
        then amount else 0
    end) as total_collected_revenue,
    sum(case
        when payment_status = 'success'
        and post_closure_flag = 1
        then amount else 0
    end) as post_closure_revenue,
    sum(case
        when payment_status = 'success'
        and post_closure_flag = 0
        then amount else 0
    end) as non_post_closure_revenue
from vw_cityfurnish_analysis;

--Final Data Quality Summary

--Verifying final row counts
select
    'customers_raw' as table_name,
    count(*) as total_rows,
    count(distinct customer_id) as unique_ids
from customers_raw

union all

select
    'rentals_raw',
    count(*),
    count(distinct rental_id)
from rentals_raw

union all

select
    'payments_raw',
    count(*),
    count(distinct payment_id)
from payments_raw

union all

select
    'customers',
    count(*),
    count(distinct customer_id)
from customers

union all

select
    'rentals',
    count(*),
    count(distinct rental_id)
from rentals

union all

select
    'payments',
    count(*),
    count(distinct payment_id)
from payments;




