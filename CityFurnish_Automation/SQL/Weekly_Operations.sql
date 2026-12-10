DECLARE @week_start DATE = ?;
DECLARE @week_end DATE = ?;

SELECT

    (SELECT COUNT(*)
     FROM dbo.rentals
     WHERE start_date BETWEEN @week_start AND @week_end)
     AS new_rentals,

    (SELECT COUNT(*)
     FROM dbo.customers
     WHERE signup_date BETWEEN @week_start AND @week_end)
     AS new_customers,

    (SELECT COUNT(*)
     FROM dbo.rentals
     WHERE end_date BETWEEN @week_start AND @week_end)
     AS rental_closures,

    (SELECT COUNT(*)
     FROM dbo.rentals
     WHERE start_date <= @week_end
     AND (
         end_date IS NULL
         OR end_date > @week_end
     ))
     AS active_rentals;