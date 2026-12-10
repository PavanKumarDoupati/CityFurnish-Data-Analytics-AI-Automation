import pyodbc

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

cursor.execute("SELECT COUNT(*) FROM customers")
customers = cursor.fetchone()[0]

cursor.execute("SELECT COUNT(*) FROM rentals")
rentals = cursor.fetchone()[0]

cursor.execute("SELECT COUNT(*) FROM payments")
payments = cursor.fetchone()[0]

print("Total Customers:", customers)
print("Total Rentals:", rentals)
print("Total Payments:", payments)

cursor.close()
connection.close()