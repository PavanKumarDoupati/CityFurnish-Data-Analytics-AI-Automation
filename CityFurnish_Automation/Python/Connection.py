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

print("SQL Server connected successfully!")

connection.close()