import pyodbc
import pandas as pd
import json

from pathlib import Path
from datetime import timedelta


# 1. Database connection

server = r'localhost\SQLEXPRESS'
database = 'CityFurnish_Assessment'

connection = pyodbc.connect(
    'DRIVER={ODBC Driver 18 for SQL Server};'
    f'SERVER={server};'
    f'DATABASE={database};'
    'Trusted_Connection=yes;'
    'TrustServerCertificate=yes;',
    timeout=10
)

cursor = connection.cursor()

print("Database connected successfully")


# 2. Project folder

base_path = Path(__file__).resolve().parent.parent


# 3. Determine reporting week

cursor.execute(
    "SELECT MAX(payment_date) FROM dbo.payments"
)

latest_date = cursor.fetchone()[0]

if latest_date is None:
    raise ValueError("No payment data available")

week_end = latest_date - timedelta(
    days=(latest_date.weekday() + 1) % 7
)

week_start = week_end - timedelta(days=6)

print("Latest payment date:", latest_date)
print("Reporting start:", week_start)
print("Reporting end:", week_end)


# 4. Function to execute SQL files

def execute_sql_file(filename, start_date, end_date):

    file_path = base_path / 'SQL' / filename

    query = file_path.read_text(encoding='utf-8-sig')

    cursor.execute(query, start_date, end_date)

    columns = [
        column[0]
        for column in cursor.description
    ]

    row = cursor.fetchone()

    return dict(zip(columns, row))


# 5. Calculate current week metrics

revenue = execute_sql_file(
    'weekly_revenue.sql',
    week_start,
    week_end
)

operations = execute_sql_file(
    'weekly_operations.sql',
    week_start,
    week_end
)


# 6. Calculate previous week revenue

previous_start = week_start - timedelta(days=7)

previous_end = week_end - timedelta(days=7)

previous_revenue = execute_sql_file(
    'weekly_revenue.sql',
    previous_start,
    previous_end
)


# 7. Percentage calculation function

def percentage(numerator, denominator):

    if denominator == 0:
        return None

    return round(
        float(numerator) / float(denominator) * 100,
        2
    )


# 8. Calculate percentage KPIs

success_rate = percentage(
    revenue['successful_payments'],
    revenue['total_attempts']
)

post_closure_rate = percentage(
    revenue['post_closure_payments'],
    revenue['total_attempts']
)

wow_growth = percentage(
    revenue['collected_revenue']
    - previous_revenue['collected_revenue'],

    previous_revenue['collected_revenue']
)


# 9. Combine all 10 KPIs

weekly_kpis = {

    'week_start': str(week_start),

    'week_end': str(week_end),

    'collected_revenue':
        float(revenue['collected_revenue']),

    'failed_payment_value':
        float(revenue['failed_amount']),

    'payment_success_rate':
        success_rate,

    'wow_revenue_growth':
        wow_growth,

    'new_rentals':
        operations['new_rentals'],

    'active_rentals':
        operations['active_rentals'],

    'rental_closures':
        operations['rental_closures'],

    'post_closure_payment_rate':
        post_closure_rate,

    'new_customers':
        operations['new_customers'],

    'paying_customers':
        revenue['paying_customers']
}


# 10. Display weekly KPIs

print("\nWeekly Business KPIs")

for key, value in weekly_kpis.items():
    print(key, ":", value)


# 11. Validate payment counts

print("\nStarting data validation...")

if revenue['total_attempts'] != (
    revenue['successful_payments']
    + revenue['failed_payments']
):
    raise ValueError("Payment count validation failed")

print("Payment count validation passed")


# 12. Financial reconciliation

if revenue['attempted_amount'] != (
    revenue['collected_revenue']
    + revenue['failed_amount']
):
    raise ValueError("Financial reconciliation failed")

print("Financial reconciliation passed")


# 13. Check duplicate payment IDs

cursor.execute("""
    SELECT COUNT(*) - COUNT(DISTINCT payment_id)
    FROM dbo.payments
""")

duplicate_payments = cursor.fetchone()[0]

if duplicate_payments != 0:
    raise ValueError("Duplicate payment IDs detected")

print("Duplicate payment validation passed")


# 14. Validate the master analysis view

cursor.execute("""

    SELECT
        COUNT(*),

        COALESCE(SUM(amount), 0),

        COALESCE(SUM(CASE
            WHEN status = 'success'
            THEN amount ELSE 0 END), 0)

    FROM dbo.payments

    WHERE payment_date BETWEEN ? AND ?

""", week_start, week_end)

original = cursor.fetchone()

if (
    original[0] != revenue['total_attempts']
    or original[1] != revenue['attempted_amount']
    or original[2] != revenue['collected_revenue']
):
    raise ValueError("Master view reconciliation failed")

print("Master view reconciliation passed")


# 15. Validate payment success rate

if revenue['total_attempts'] == 0:
    raise ValueError("No payment records for reporting week")

if success_rate is None or not 0 <= success_rate <= 100:
    raise ValueError("Invalid payment success rate")

print("Payment success rate validation passed")


# 16. Data completeness warnings

cursor.execute(
    "SELECT MAX(start_date) FROM dbo.rentals"
)

last_rental_date = cursor.fetchone()[0]

warnings = [
    "Reporting cutoff inferred from payment dates. "
    "Source coverage has not been independently confirmed."
]

if (
    last_rental_date is None
    or last_rental_date < week_start
):
    warnings.append(
        "No recent rental starts recorded. "
        "Verify rental export completeness."
    )

for warning in warnings:
    print("WARNING:", warning)

print("\nAll implemented KPI checks passed")


# 17. Close database connection

cursor.close()
connection.close()

print("Database connection closed")


# 18. Create Reports folder

reports_path = base_path / 'Reports'

reports_path.mkdir(
    parents=True,
    exist_ok=True
)


# 19. Export CSV report

report_df = pd.DataFrame([weekly_kpis])

csv_path = reports_path / (
    f'Weekly_KPIs_{week_end}.csv'
)

report_df.to_csv(
    csv_path,
    index=False
)

print("CSV report created:", csv_path)


# 20. Prepare JSON report

report_data = {

    'validation_status': 'passed',

    'source': 'CityFurnish_Assessment',

    'metrics': weekly_kpis,

    'warnings': warnings,

    'last_payment_date': str(latest_date),

    'last_rental_start': str(last_rental_date),

    'reporting_basis': 'Latest available payment data'
}


# 21. Export JSON report

json_path = reports_path / (
    f'Weekly_KPIs_{week_end}.json'
)

with open(
    json_path,
    'w',
    encoding='utf-8'
) as file:

    json.dump(
        report_data,
        file,
        indent=4,
        allow_nan=False
    )

print("JSON report created:", json_path)

print("\nAutomation completed successfully!")