# CityFurnish – Data Analytics & AI Automation

## Project Overview

An end-to-end data analytics project designed to analyze furniture rental business performance, identify data-quality issues, evaluate customer retention, forecast rental demand and automate weekly business reporting using local AI.

## Project Objectives

- Profile, clean and validate structured business datasets.
- Analyze revenue trends and customer retention.
- Identify payment failures and potential recovery opportunities.
- Forecast weekly rental demand for eight weeks.
- Develop an interactive business intelligence dashboard.
- Automate weekly KPI reporting using local AI.

## Dataset Overview

| Dataset | Records |
|---|---:|
| Customers | 500 |
| Rentals | 660 |
| Payments | 2,155 |
| Total | 3,315 |

The project uses synthetic furniture rental data.

## Technologies Used

- Microsoft SQL Server
- SQL Server Management Studio
- Python
- Pandas and NumPy
- Scikit-learn
- Matplotlib
- Google Colab
- Microsoft Power BI
- DAX
- Ollama
- Qwen 2.5
- Windows Task Scheduler
- Visual Studio Code

## Project Modules

### 1. Data Foundation

- Data profiling and cleaning
- Duplicate and missing-value checks
- Referential integrity validation
- Payment anomaly detection
- Financial reconciliation
- Master analytical view creation

### 2. Business Analysis

- Monthly collected revenue analysis
- New versus existing customer revenue
- City and product-category analysis
- Customer cohort retention
- Payment failure segmentation
- Potential revenue recovery estimation
- Operational insights

### 3. Demand Forecasting

- Weekly rental demand aggregation
- Moving Average
- Linear Regression
- Naive Forecast
- MAE and RMSE evaluation
- Eight-week demand forecasting
- Product-category demand estimation
- Observation-cutoff sensitivity analysis

### 4. Power BI Dashboard

The dashboard consists of three pages:

- Executive Overview
- Customer and Payment Analysis
- Demand Forecast

The dashboard includes ten business KPIs covering revenue, operations and customer health.

## Dashboard Preview

### Executive Overview

![Executive Overview](Screenshots/Part_4_KPI_Dashboard/Executive_Overview.png)

### Customer and Payment Analysis

![Customer Analysis](Screenshots/Part_4_KPI_Dashboard/Customer_Payment_Analysis.png)

### Demand Forecast

![Demand Forecast](Screenshots/Part_4_KPI_Dashboard/Demand_Forecast.png)

### 5. AI-Native Automation

The automation prototype integrates SQL Server, Python and Ollama to calculate weekly business KPIs and generate AI-assisted executive reports.

Key features:

- Automated SQL query execution
- Financial reconciliation
- CSV and JSON report generation
- Local AI business recommendations
- AI response validation
- Hallucination prevention
- Execution logging
- Weekly task scheduling design

## Automation Workflow

SQL Server → Python → KPI Validation → JSON → Ollama → AI Response Validation → Executive Report

## Running the Automation

1. Configure the SQL Server database and connection settings.
2. Install the required Python packages.
3. Install Ollama and download the Qwen 2.5 1.5B model.
4. Configure the Python executable path in the batch file.
5. Execute run_automation.bat.
6. Review the generated reports and execution logs.

## Project Limitations

The implemented prototype operates on the existing cleaned database. Automated fresh-data ingestion, complete scheduled business analysis and Power BI Service refresh are proposed production enhancements.

Failed payment amounts represent potential recovery exposure rather than confirmed outstanding debt.

## AI Usage

ChatGPT was used extensively for code development, methodology, debugging and documentation. Ollama with Qwen 2.5 was used for local AI integration and controlled business recommendations.

## Author

Doupati Pavan Kumar

B.Sc. Computer Data Science and Data Analytics Engineering

Loyola Academy
