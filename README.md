1. Table: salesorders1
    Columns:
    Order Date (text)
    Order ID (int)
    Product (text)
    Product_ID (bigint)
    Categorie (text)
    Purchase Address (text)
    Quantity Ordered (int)
    Price Each (double)
    Cost price (double)

Note: Order Date is stored as text and needs conversion for date operations.


2. Objective
    Analyze monthly revenue
    Analyze monthly order volume
    Perform analysis by product category
    Optionally include region/city trends extracted from Purchase Address
    Automate monthly summary updates using triggers


3. Methodology
  -Data Cleaning & Preparation
    Trim whitespace from Order Date
    Convert Order Date text to proper DATE format using STR_TO_DATE()

  -Monthly Aggregation
    Extract year and month using EXTRACT()
    Calculate monthly revenue: SUM(Quantity Ordered * Price Each)
    Calculate monthly order volume: COUNT(DISTINCT Order ID)

  -Category & City wise Analysis
    Aggregate revenue and orders by Categorie

  -Automation (Trigger)
    Used an AFTER INSERT trigger to maintain a monthly_summary table that updates revenue and order counts automatically when new orders are inserted.


4. Key Insights
    Identify peak months and slow months in sales
    Determine best-selling categories per month
    Trigger automation ensures real-time updates to the summary table

Detailed info is in sales_result.pdf
