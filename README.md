# Supply Chain Intelligence: End-to-End Performance

A one-page Power BI dashboard that answers one business question:

**Why are so many orders delivered late, and where should the business fix it first?**

![Dashboard screenshot](Dashboard/dashboard.png)

---

## Key Finding

**Late delivery is a shipping mode problem, not a region problem.**

- **54.8%** of orders are delivered late. The target is under 10%.
- Every market has almost the same late rate (54.1% to 55.3%), so changing the region will not fix it.
- **First Class** orders are late **95.3%** of the time, and **Second Class** orders **77%**. **Standard Class** is late only **38.1%** of the time. First and Second Class drive the problem.
- **$20.1M** of revenue (about 55% of the total $36.78M) sits in late orders.
- **$2.14M** of profit (about 54% of the total $3.97M) comes from late orders.

**Recommendation:** Fix First Class and Second Class delivery first. Review the promised delivery times and the carrier performance for these two modes.

---

## Repository Structure

| Folder | What is inside |
|---|---|
| [`CaseStudy/`](CaseStudy/) | Business case study with recommendations and a 30/60/90-day plan |
| [`Dashboard/`](Dashboard/) | Power BI file (.pbix), DAX measures and dashboard screenshot |
| [`Dataset/`](Dataset/) | Dataset description |
| [`SQL/`](SQL/) | MySQL queries used to prepare and analyse the data |

---

## Business Questions Answered

1. How many orders are late, and how far are we from the 10% target?
2. Is the problem in specific regions or markets?
3. Which shipping modes cause the most late deliveries?
4. How much revenue and profit is at risk because of late orders?
5. Which products and categories make the most profit?
6. How are sales and profit changing over time?

---

## Dashboard Overview

The dashboard has one page with filters for **Order Date, Region, Category, Shipping Mode and Customer Segment**.

| Section | What it shows |
|---|---|
| KPI cards | Total Revenue ($36.78M) and Total Profit ($3.97M) |
| Delivery gauge | Overall late rate (54.8%) against the 10% target |
| Market Performance | Late rate for LATAM, Europe, Pacific Asia, USCA and Africa |
| Delivery Risk Matrix | Late-delivery risk by shipping mode and market (red, yellow, green) |
| Monthly Performance | Sales and profit trend by order date |
| Top Categories by Profit | Fishing leads with $0.76M profit (19% of total) |
| Insights banner | Key insights and recommendations in plain language |

---

## Key Measures (DAX)

| Measure | What it does |
|---|---|
| **Total Revenue** | Sum of sales |
| **Total Profit** | Sum of profit |
| **Total Orders** | Count of unique orders |
| **Profit Margin %** | Total Profit divided by Total Revenue |
| **Average Order Value** | Total Revenue divided by Total Orders |
| **Late Delivery Rate %** | Late orders divided by total orders |
| **Average Shipping Days** | Average days between order date and shipping date (about 3.5 days) |
| **Revenue at Risk** | Sales from orders with "Late delivery" status |
| **Revenue at Risk %** | Revenue at Risk divided by Total Revenue |
| **Profit at Risk** | Profit from orders with "Late delivery" status |
| **Loss Making Item Rate %** | Share of order items with negative profit |

Full list of measures with formulas: [Dashboard/DAX_Measures.md](Dashboard/DAX_Measures.md)

Example:

```
Late Delivery Rate % =
DIVIDE (
    CALCULATE (
        DISTINCTCOUNT ( dataco_cleaned[order_id] ),
        dataco_cleaned[delivery_status] = "Late delivery"
    ),
    DISTINCTCOUNT ( dataco_cleaned[order_id] )
)
```

The gauge, the market bars and the risk colours are all built with custom **SVG measures** in DAX, so the dashboard has a custom look instead of the default Power BI visuals.

---

## Dataset

- **Source:** DataCo Smart Supply Chain dataset (public dataset)
- **Table used:** `dataco_cleaned`
- **Period:** January 2015 to January 2018
- **Main fields:** order date, shipping date, sales, profit, quantity, region, market, shipping mode, delivery status, category, customer segment

---

## Data Preparation and Analysis (SQL)

- Used **MySQL** to prepare and analyse the raw DataCo data before loading it into Power BI
- Wrote and ran the SQL scripts in **VS Code**
- The cleaned data is the `dataco_cleaned` table used in the dashboard
- All queries are in the [`SQL/`](SQL/) folder

---

## Tools Used

- MySQL (data preparation and cleaning)
- VS Code (writing SQL scripts)
- Power BI Desktop
- DAX (measures, SVG visuals)
- Data modelling in Power BI (Power Query, Calendar table)

---

## How to Use This Project

1. Download `Supply-Chain-Performance-Analytics.pbix` from the [`Dashboard`](Dashboard/) folder.
2. Open it in Power BI Desktop.
3. Use the filters at the top to explore by date, region, category, shipping mode and customer segment.

---

## What I Learned

- How to turn a business question into KPIs and measures.
- How to find the real cause of a problem (shipping mode) instead of the obvious one (region).
- How to build custom visuals with SVG in DAX.
- How to show money at risk, so the problem has a clear business impact.
