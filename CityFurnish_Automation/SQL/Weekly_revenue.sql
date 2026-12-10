DECLARE @week_start DATE = ?;
DECLARE @week_end DATE = ?;

SELECT
    COUNT(*) AS total_attempts,

    COUNT(CASE WHEN payment_status = 'success'
        THEN 1 END) AS successful_payments,

    COUNT(CASE WHEN payment_status = 'failed'
        THEN 1 END) AS failed_payments,

    COALESCE(SUM(CASE
        WHEN payment_status = 'success'
        THEN amount ELSE 0 END), 0)
        AS collected_revenue,

    COALESCE(SUM(CASE
        WHEN payment_status = 'failed'
        THEN amount ELSE 0 END), 0)
        AS failed_amount,

    COALESCE(SUM(amount), 0)
        AS attempted_amount,

    COUNT(DISTINCT CASE
        WHEN payment_status = 'success'
        THEN customer_id END)
        AS paying_customers,

    COALESCE(SUM(post_closure_flag), 0)
        AS post_closure_payments

FROM dbo.vw_cityfurnish_analysis

WHERE payment_date BETWEEN @week_start AND @week_end;