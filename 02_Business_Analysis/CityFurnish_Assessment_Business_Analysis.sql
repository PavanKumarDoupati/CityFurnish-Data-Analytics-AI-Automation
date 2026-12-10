use cityfurnish_assessment;
go

--Verify Analysis view
select top 10 *
from vw_cityfurnish_analysis;

--Verifying the record counts
select
    count(*) as total_payments,
    count(distinct payment_id) as unique_payments,
    count(distinct rental_id) as total_rentals,
    count(distinct customer_id) as total_customers
from vw_cityfurnish_analysis;

--Monthly Collected Revenue

--Caluclating Monthly revenue
select
    year(payment_date) as revenue_year,
    month(payment_date) as revenue_month,
    count(*) as successful_payments,
    sum(amount) as collected_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by year(payment_date),
         month(payment_date)
order by revenue_year, revenue_month;

--Month over Month Revenue Growth

--Calculating revenue growth
;with monthly_revenue as (
    select
        year(payment_date) as revenue_year,
        month(payment_date) as revenue_month,
        sum(amount) as revenue
    from vw_cityfurnish_analysis
    where payment_status = 'success'
    group by year(payment_date),
             month(payment_date)
),
previous_month as (
    select *,
        lag(revenue) over (
            order by revenue_year, revenue_month
        ) as previous_revenue
    from monthly_revenue
)
select
    revenue_year,
    revenue_month,
    revenue,
    previous_revenue,
    revenue - previous_revenue as revenue_change,
    round(
        100.0 * (revenue - previous_revenue)
        / nullif(previous_revenue, 0), 2
    ) as growth_percentage
from previous_month
order by revenue_year, revenue_month;

--New Customer vs Existing Customer Revenue

--Classifying Customers
select
    customer_id,
    signup_date,
    payment_date,
    amount,
    case
        when year(signup_date) = year(payment_date)
         and month(signup_date) = month(payment_date)
        then 'new customer'
        else 'existing customer'
    end as customer_type
from vw_cityfurnish_analysis
where payment_status = 'success';

--Calculating Monthly Revenue by Customer Type
select
    year(payment_date) as revenue_year,
    month(payment_date) as revenue_month,
    sum(case
        when year(signup_date) = year(payment_date)
         and month(signup_date) = month(payment_date)
        then amount else 0
    end) as new_customer_revenue,
    sum(case
        when datediff(month, signup_date, payment_date) > 0
        then amount else 0
    end) as existing_customer_revenue,
    sum(amount) as total_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by year(payment_date),
         month(payment_date)
order by revenue_year, revenue_month;

--Revenue By City

--Calculating Total Revenue by city
select
    city,
    count(distinct customer_id) as paying_customers,
    count(*) as successful_payments,
    sum(amount) as collected_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by city
order by collected_revenue desc;

--Calculating Monthly Revenue by City
select
    year(payment_date) as revenue_year,
    month(payment_date) as revenue_month,
    city,
    sum(amount) as collected_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by year(payment_date),
         month(payment_date),
         city
order by revenue_year,
         revenue_month,
         collected_revenue desc;


--Revenue by Product Category

--Calculating revenue by Product Category
select
    product_category,
    count(distinct rental_id) as paying_rentals,
    count(*) as successful_payments,
    sum(amount) as collected_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by product_category
order by collected_revenue desc;

--Calculating Monthly Revenue by Product Category
select
    year(payment_date) as revenue_year,
    month(payment_date) as revenue_month,
    product_category,
    sum(amount) as collected_revenue
from vw_cityfurnish_analysis
where payment_status = 'success'
group by year(payment_date),
         month(payment_date),
         product_category
order by revenue_year,
         revenue_month,
         collected_revenue desc;


--Revenue Driver's Growth

--Revenue Decline by Customer Type
;with customer_revenue as (
    select
        month(payment_date) as payment_month,
        amount,
        case
            when datediff(month, signup_date, payment_date) = 0
            then 'new customer'
            else 'existing customer'
        end as customer_type
    from vw_cityfurnish_analysis
    where payment_status = 'success'
      and year(payment_date) = 2026
)
select
    customer_type,
    sum(case when payment_month = 6
        then amount else 0 end) as june_revenue,
    sum(case when payment_month = 10
        then amount else 0 end) as october_revenue,
    sum(case when payment_month = 10
        then amount else 0 end)
    -
    sum(case when payment_month = 6
        then amount else 0 end) as revenue_change
from customer_revenue
group by customer_type;


--Revenue Decline by City
select
    city,
    sum(case when month(payment_date) = 6
        then amount else 0 end) as june_revenue,
    sum(case when month(payment_date) = 10
        then amount else 0 end) as october_revenue,
    sum(case when month(payment_date) = 10
        then amount else 0 end)
    -
    sum(case when month(payment_date) = 6
        then amount else 0 end) as revenue_change
from vw_cityfurnish_analysis
where payment_status = 'success'
  and year(payment_date) = 2026
  and month(payment_date) in (6, 10)
group by city
order by revenue_change;

--Revenue Decline by Product Category
select
    product_category,
    sum(case when month(payment_date) = 6
        then amount else 0 end) as june_revenue,
    sum(case when month(payment_date) = 10
        then amount else 0 end) as october_revenue,
    sum(case when month(payment_date) = 10
        then amount else 0 end)
    -
    sum(case when month(payment_date) = 6
        then amount else 0 end) as revenue_change
from vw_cityfurnish_analysis
where payment_status = 'success'
  and year(payment_date) = 2026
  and month(payment_date) in (6, 10)
group by product_category
order by revenue_change;

--Revenue Sensitivity Analysis
select
    year(payment_date) as revenue_year,
    month(payment_date) as revenue_month,
    sum(amount) as total_revenue,
    sum(case when post_closure_flag = 1
        then amount else 0 end) as post_closure_revenue,
    sum(case when post_closure_flag = 0
        then amount else 0 end) as revenue_without_flagged_payments
from vw_cityfurnish_analysis
where payment_status = 'success'
group by year(payment_date),
         month(payment_date)
order by revenue_year, revenue_month;

--Customer Cohort Retention Analysis

--Calculating Customer Cohort sizes 
select
    year(signup_date) as signup_year,
    month(signup_date) as signup_month,
    count(*) as cohort_size
from customers
group by year(signup_date),
         month(signup_date)
order by signup_year, signup_month;

--Calculating Customer Age at the time Payment
select
    customer_id,
    signup_date,
    payment_date,
    datediff(month, signup_date, payment_date)
        as month_number,
    amount,
    payment_status
from vw_cityfurnish_analysis
where payment_status = 'success'
order by customer_id, payment_date;

--Verifying the last available payment date
select max(payment_date) as last_payment_date
from payments;

--Calculating Cohort Retentions rates
;with cohort_data as (
    select
        c.customer_id,
        datefromparts(
            year(c.signup_date),
            month(c.signup_date), 1
        ) as cohort_month,
        datediff(month,
            c.signup_date, v.payment_date
        ) as month_number
    from customers c
    left join vw_cityfurnish_analysis v
    on c.customer_id = v.customer_id
    and v.payment_status = 'success'
)
select
    cohort_month,
    count(distinct customer_id) as cohort_size,
    case
        when eomonth(cohort_month, 1) <= '20261031'
        then round(
            100.0 * count(distinct case
                when month_number = 1
                then customer_id end)
            / count(distinct customer_id), 2)
    end as month_1_retention,
    case
        when eomonth(cohort_month, 2) <= '20261031'
        then round(
            100.0 * count(distinct case
                when month_number = 2
                then customer_id end)
            / count(distinct customer_id), 2)
    end as month_2_retention,
    case
        when eomonth(cohort_month, 3) <= '20261031'
        then round(
            100.0 * count(distinct case
                when month_number = 3
                then customer_id end)
            / count(distinct customer_id), 2)
    end as month_3_retention,
    case
        when eomonth(cohort_month, 6) <= '20261031'
        then round(
            100.0 * count(distinct case
                when month_number = 6
                then customer_id end)
            / count(distinct customer_id), 2)
    end as month_6_retention
from cohort_data
group by cohort_month
order by cohort_month;

--Customer Retention Drop-off Analysis

--Identifying Retention drop-off by month
select
    m.month_number,
    count(distinct c.customer_id)
        as eligible_customers,
    count(distinct v.customer_id)
        as paying_customers,
    round(
        100.0 * count(distinct v.customer_id)
        / count(distinct c.customer_id), 2
    ) as retention_rate
from customers c
cross join (
    values (1), (2), (3), (4), (5), (6)
) as m(month_number)
left join vw_cityfurnish_analysis v
on c.customer_id = v.customer_id
and v.payment_status = 'success'
and datediff(month,
    c.signup_date, v.payment_date
) = m.month_number
where c.signup_date < '20260501'
group by m.month_number
order by m.month_number;

--Calculating Retention by Channel
select
    c.channel,
    count(distinct c.customer_id)
        as eligible_customers,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 1
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_1_retention,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 2
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_2_retention,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 3
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_3_retention
from customers c
left join vw_cityfurnish_analysis v
on c.customer_id = v.customer_id
and v.payment_status = 'success'
where c.signup_date < '20260801'
group by c.channel
order by month_3_retention desc;

--Calculating Rentention by City
select
    c.city,
    count(distinct c.customer_id)
        as eligible_customers,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 1
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_1_retention,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 2
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_2_retention,
    round(
        100.0 * count(distinct case
            when datediff(month,
                c.signup_date, v.payment_date) = 3
            then c.customer_id end)
        / count(distinct c.customer_id), 2
    ) as month_3_retention
from customers c
left join vw_cityfurnish_analysis v
on c.customer_id = v.customer_id
and v.payment_status = 'success'
where c.signup_date < '20260801'
group by c.city
order by month_3_retention desc;


--Retention Sensitivity Analysis
select
    m.month_number,
    count(distinct c.customer_id)
        as cohort_size,
    count(distinct v.customer_id)
        as all_paying_customers,
    count(distinct case
        when v.post_closure_flag = 0
        then v.customer_id end)
        as non_flagged_paying_customers,
    round(
        100.0 * count(distinct v.customer_id)
        / count(distinct c.customer_id), 2
    ) as original_retention,
    round(
        100.0 * count(distinct case
            when v.post_closure_flag = 0
            then v.customer_id end)
        / count(distinct c.customer_id), 2
    ) as adjusted_retention
from customers c
cross join (
    values (1), (2), (3), (4), (5), (6)
) as m(month_number)
left join vw_cityfurnish_analysis v
on c.customer_id = v.customer_id
and v.payment_status = 'success'
and datediff(month,
    c.signup_date, v.payment_date
) = m.month_number
where c.signup_date < '20260501'
group by m.month_number
order by m.month_number;

--Payment Failure Analysis

--Calculating Failed and Sucesssful Payments
select
    payment_status,
    count(*) as total_transactions,
    sum(amount) as total_amount
from vw_cityfurnish_analysis
group by payment_status;

--Calculating Payment failure rate
select
    count(*) as total_payments,
    sum(case when payment_status = 'failed'
        then 1 else 0 end) as failed_payments,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then 1 else 0 end)
        / count(*), 2
    ) as failure_rate
from vw_cityfurnish_analysis;

--Calculating Financial Failure Percentage
select
    sum(amount) as attempted_amount,
    sum(case when payment_status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then amount else 0 end)
        / sum(amount), 2
    ) as amount_failure_percentage
from vw_cityfurnish_analysis;

--Monthly Payment Failure Trend
select
    year(payment_date) as payment_year,
    month(payment_date) as payment_month,
    count(*) as total_attempts,
    sum(case when payment_status = 'failed'
        then 1 else 0 end) as failed_payments,
    sum(case when payment_status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then 1 else 0 end)
        / count(*), 2
    ) as failure_rate
from vw_cityfurnish_analysis
group by year(payment_date),
         month(payment_date)
order by payment_year, payment_month;

--Payment Failure by Channel

--Calculating Failed Payments by Channel
select
    channel,
    count(*) as total_attempts,
    sum(case when payment_status = 'failed'
        then 1 else 0 end) as failed_payments,
    sum(case when payment_status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then 1 else 0 end)
        / count(*), 2
    ) as failure_rate
from vw_cityfurnish_analysis
group by channel
order by failed_amount desc;

--Calculating each's Channel contribution to failed amounts
select
    channel,
    sum(amount) as failed_amount,
    round(
        100.0 * sum(amount) /
        (select sum(amount)
         from payments
         where status = 'failed'), 2
    ) as contribution_percentage
from vw_cityfurnish_analysis
where payment_status = 'failed'
group by channel
order by failed_amount desc;

--Payment Failures by City

--Calculating Failed Payments by city
select
    city,
    count(*) as total_attempts,
    sum(case when payment_status = 'failed'
        then 1 else 0 end) as failed_payments,
    sum(case when payment_status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then 1 else 0 end)
        / count(*), 2
    ) as failure_rate
from vw_cityfurnish_analysis
group by city
order by failed_amount desc; 

--Payment Failures by Customer Age

--Calculating Customer Age
select
    customer_id,
    signup_date,
    payment_date,

    datediff(month, signup_date, payment_date)
        as customer_age,
    amount,
    payment_status
from vw_cityfurnish_analysis;

--Creating Customer Age Groups
select
    customer_id,
    signup_date,
    payment_date,
    amount,
    payment_status,
    case
        when datediff(month, signup_date, payment_date) = 0
        then 'month 0'
        when datediff(month, signup_date, payment_date)
            between 1 and 2
        then 'months 1-2'
        when datediff(month, signup_date, payment_date)
            between 3 and 5
        then 'months 3-5'
        else 'month 6+'
    end as customer_age_group
from vw_cityfurnish_analysis;

--Calculating Payment Failure by Age group
;with customer_age as (
    select
        amount,
        payment_status,
        case
            when datediff(month, signup_date, payment_date) = 0
            then 'month 0'
            when datediff(month, signup_date, payment_date)
                between 1 and 2
            then 'months 1-2'
            when datediff(month, signup_date, payment_date)
                between 3 and 5
            then 'months 3-5'
            else 'month 6+'
        end as age_group
    from vw_cityfurnish_analysis
)
select
    age_group,
    count(*) as total_attempts,
    sum(case when payment_status = 'failed'
        then 1 else 0 end) as failed_payments,
    sum(case when payment_status = 'failed'
        then amount else 0 end) as failed_amount,
    round(
        100.0 * sum(case
            when payment_status = 'failed'
            then 1 else 0 end)
        / count(*), 2
    ) as failure_rate
from customer_age
group by age_group
order by failed_amount desc;

--Revenue Recovery Intervention

--Seprating Normal and Post-Closure failed Payments
select
    post_closure_flag,
    count(*) as failed_payments,
    sum(amount) as failed_amount
from vw_cityfurnish_analysis
where payment_status = 'failed'
group by post_closure_flag;

--Identifying the Priority recovry segment
select
    count(*) as failed_payments,
    sum(amount) as failed_amount
from vw_cityfurnish_analysis
where payment_status = 'failed'
  and post_closure_flag = 0
  and datediff(month, signup_date, payment_date)
      between 1 and 2;

--Estimate Recoverable Revenue
select
    sum(amount) as eligible_failed_amount,
    round(sum(amount) * 0.10, 2)
        as conservative_recovery,
    round(sum(amount) * 0.30, 2)
        as moderate_recovery,
    round(sum(amount) * 0.50, 2)
        as optimistic_recovery
from vw_cityfurnish_analysis
where payment_status = 'failed'
  and post_closure_flag = 0;

--Identifying a conservative pilot group
;with latest_payment as (
    select
        rental_id,
        customer_id,
        payment_date,
        amount,
        payment_status,
        rental_status,
        row_number() over (
            partition by rental_id
            order by payment_date desc,
                     payment_id desc
        ) as rn
    from vw_cityfurnish_analysis
)
select
    count(*) as candidate_rentals,
    sum(amount) as candidate_amount,
    round(sum(amount) * 0.30, 2)
        as estimated_recovery
from latest_payment
where rn = 1
  and rental_status = 'active'
  and payment_status = 'failed';

--Additional Opernational Insight

--Identifying eligible rental contracts
select *
from rentals
where start_date < '20261001'
  and (
      end_date is null
      or end_date > '20261031');

--Identifying rentals without successful october payments
select
    r.rental_id,
    r.customer_id,
    r.product_category,
    r.start_date,
    r.end_date,
    r.monthly_rent
from rentals r
left join payments p
on r.rental_id = p.rental_id
and p.status = 'success'
and p.payment_date >= '20261001'
and p.payment_date < '20261101'
where r.start_date < '20261001'
and (
    r.end_date is null
    or r.end_date > '20261031'
)
and p.payment_id is null;

--Quantify the Financial Exposure
select
    count(*) as affected_rentals,
    sum(r.monthly_rent) as monthly_rent_exposure
from rentals r
left join payments p
on r.rental_id = p.rental_id
and p.status = 'success'
and p.payment_date >= '20261001'
and p.payment_date < '20261101'
where r.start_date < '20261001'
and (
    r.end_date is null
    or r.end_date > '20261031'
)
and p.payment_id is null;

--Identifyin whether payments were attempted
;with october_payments as (
    select
        rental_id,
        count(*) as payment_attempts,
        sum(case when status = 'success'
            then 1 else 0 end) as successful_payments
    from payments
    where payment_date >= '20261001'
      and payment_date < '20261101'
    group by rental_id
)
select
    case
        when p.payment_attempts is null
        then 'no payment attempt'
        else 'only failed attempts'
    end as payment_gap_type,
    count(*) as affected_rentals,
    sum(r.monthly_rent) as monthly_rent_exposure
from rentals r
left join october_payments p
on r.rental_id = p.rental_id
where r.start_date < '20261001'
and (
    r.end_date is null
    or r.end_date > '20261031'
)
and isnull(p.successful_payments, 0) = 0
group by
    case
        when p.payment_attempts is null
        then 'no payment attempt'
        else 'only failed attempts'
    end;

--Identifying Affected Cities
select
    c.city,
    count(*) as affected_rentals,
    sum(r.monthly_rent) as monthly_rent_exposure
from rentals r
inner join customers c
on r.customer_id = c.customer_id
left join payments p
on r.rental_id = p.rental_id
and p.status = 'success'
and p.payment_date >= '20261001'
and p.payment_date < '20261101'
where r.start_date < '20261001'
and (
    r.end_date is null
    or r.end_date > '20261031'
)
and p.payment_id is null
group by c.city
order by monthly_rent_exposure desc;


--Final Business Recommendations

--Executive business summary
--Total collected revenue
₹19,89,273

--Gross failed payments
₹2,23,172

--June to October revenue growth
-33.97%

--Payment success rate
89.42%

--Recovery scenario at 30%
₹55,683

--October rentals missing successful payment
167

