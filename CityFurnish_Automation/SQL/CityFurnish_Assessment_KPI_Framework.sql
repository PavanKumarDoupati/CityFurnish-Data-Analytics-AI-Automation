use cityfurnish_assessment;
go

--Verify the cleaned tables and view
select count(*) as total_customers
from customers;

select count(*) as total_rentals
from rentals;

select count(*) as total_payments
from payments;

select count(*) as total_records
from vw_cityfurnish_analysis;

--Actual Weekly KPI Valuees

--The Weekly Date Calculation
select top 10
    payment_id,
    payment_date,
    dateadd(
        day,
        -(datediff(day, '19000101', payment_date) % 7),
        payment_date
    ) as week_start
from payments;

--Weekly Calculated Revenue
select
    dateadd(
        day,
        -(datediff(day, '19000101', payment_date) % 7),
        payment_date
    ) as week_start,
    sum(case
        when status = 'success'
        then amount else 0
    end) as collected_revenue
from payments
where payment_date >= '20260105'
  and payment_date < '20261116'
group by dateadd(
    day,
    -(datediff(day, '19000101', payment_date) % 7),
    payment_date
)
order by week_start;

--Weekly Payment Performance
;with weekly_payments as (
    select
        dateadd(
            day,
            -(datediff(day, '19000101', payment_date) % 7),
            payment_date
        ) as week_start,
        amount,
        status
    from payments
    where payment_date >= '20260105'
      and payment_date < '20261116'
)
select
    week_start,
    count(*) as total_attempts,
    sum(case when status = 'success'
        then 1 else 0 end) as successful_payments,
    sum(case when status = 'failed'
        then 1 else 0 end) as failed_payments,
    sum(case when status = 'success'
        then amount else 0 end) as collected_revenue,
    sum(case when status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when status = 'success'
            then 1 else 0 end)
        / nullif(count(*), 0), 2
    ) as success_rate
from weekly_payments
group by week_start
order by week_start;

--Weekly Revenue Performance
;with weekly_revenue as (
    select
        dateadd(
            day,
            -(datediff(day, '19000101', payment_date) % 7),
            payment_date
        ) as week_start,
        sum(case when status = 'success'
            then amount else 0 end) as revenue
    from payments
    where payment_date >= '20260105'
      and payment_date < '20261116'
    group by dateadd(
        day,
        -(datediff(day, '19000101', payment_date) % 7),
        payment_date
    )
),
previous_week as (
    select *,
        lag(revenue) over (
            order by week_start
        ) as previous_revenue,
        lag(week_start) over (
            order by week_start
        ) as previous_week_start
    from weekly_revenue
)
select
    week_start,
    revenue,
    previous_revenue,
    case
        when datediff(day, previous_week_start,
                      week_start) = 7
        then round(
            100.0 * (revenue - previous_revenue)
            / nullif(previous_revenue, 0), 2
        )
    end as weekly_growth
from previous_week
order by week_start;

--Weekly new Rentals
select
    dateadd(
        day,
        -(datediff(day, '19000101', start_date) % 7),
        start_date
    ) as week_start,
    count(distinct rental_id) as new_rentals
from rentals
where start_date >= '20260105'
  and start_date < '20261116'
group by dateadd(
    day,
    -(datediff(day, '19000101', start_date) % 7),
    start_date
)
order by week_start;

