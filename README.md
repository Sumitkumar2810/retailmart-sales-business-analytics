# retailmart-sales-business-analytics
An end-to-end data analytics project analyzing **RetailMart** sales, customer behavior, product performance, and regional demand using **Excel**, **MySQL**, and **Power BI**.

---

## Project Overview
This project transforms RetailMart's transactional data (`Customers`, `Products`, and `Sales`) into structured SQL insights and an interactive Power BI dashboard covering revenue KPIs, category contribution, customer segmentation, city-level rankings, and time-series trends.

### Tech Stack
- **Excel:** Data cleaning, validation, and exploratory pivot checks
- **SQL (MySQL):** 19 structured business queries using Joins, Subqueries, CTEs, CASE statements, Date functions, and Window Functions (`DENSE_RANK`, `LAG`, `LEAD`, running totals)
- **Power BI:** Interactive multi-page sales & business performance dashboard

---

## Headline Business KPIs (from SQL Analysis)
| Metric | Value |
|---|---|
| **Total Orders** | `8` |
| **Total Units Sold** | `13` |
| **Total Revenue** | `₹135,491.00` |
| **Average Order Value (AOV)** | `₹16,936.38` |
| **Highest Transaction Revenue** | `₹60,000.00` |
| **Lowest Transaction Revenue** | `₹1,999.00` |

---

## Dashboard Previews

### 1. Executive Overview
![Executive Overview](01_executive_overview.png)

### 2. Product Performance
![Product Performance](02_product_performance.png)

### 3. Regional Performance
![Regional Performance](03_regional_performance.png)

### 4. Customer Insights
![Customer Insights](04_customer_insights.png)

### 5. Business Insights
![Business Insights](05_business_insights.png)

---

## SQL Analysis Structure (`retailmart_analysis.sql`)
1. **Overall Business KPIs & Transaction Details (Q1–Q3):** Core sales KPIs, line-item customer revenue, and referential integrity checks.
2. **Product & Category Performance (Q4–Q8):** Revenue share by category, Top 3 products, above-average product detection (overall & within-category), and High/Medium/Low revenue tiers.
3. **Customer Segmentation & Value Analysis (Q9–Q12):** Order frequency, above-average spenders, and High/Medium/Low Value customer tiering with rankings.
4. **Regional Performance (Q13):** City-level order volume, revenue contribution percentage, and `DENSE_RANK` standings.
5. **Time-Series & Window Functions (Q14–Q19):** Year/month/quarter breakdowns, day-of-week trends, cumulative running totals, and `LAG`/`LEAD` transaction comparisons.

---

## Files in This Repository
- `*.pbix` — Interactive Power BI dashboard
- `retailmart_analysis.sql` — Complete commented MySQL script (19 queries)
- `01_*.png` – `05_*.png` — Dashboard page screenshots
