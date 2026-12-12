# Integrated Supply Chain Performance & Operational Analytics

An end-to-end data analytics project exploring **sales, inventory,
warehouse fulfillment, and shipping operations** using Excel, Python,
SQL Server, and Power BI.

## Project Overview

This project analyses supply chain performance from 2015 to 2017. It
uses data exploration, cleaning, SQL analysis, and interactive Power BI
dashboards to identify operational patterns and present actionable
business insights.

## Objectives

-   Analyse sales and profit across departments, products, and customer
    markets.
-   Explore inventory quantities, monthly trends, and calculated
    inventory costs.
-   Examine shipment-mode distribution and scheduled shipping durations.
-   Review product-level warehouse fulfillment times.
-   Present findings through interactive dashboards and business
    recommendations.

## Tools & Technologies

-   **Excel** -- Initial data exploration and analysis
-   **Python (pandas, Jupyter Notebook)** -- Data cleaning, validation,
    and EDA
-   **SQL Server (SSMS)** -- Database development and analytical queries
-   **Power BI** -- Data modelling, DAX measures, and dashboards
-   **draw.io** -- Entity Relationship Diagram

## Dataset Overview

The project uses three datasets covering different aspects of supply chain operations.

| Dataset | Records | Description |
|---|---:|---|
| Orders & Shipments | 30,871 | Order items, sales, profit, customer information, and shipment details |
| Inventory | 4,200 | Monthly inventory quantities and unit costs by product |
| Fulfillment | 118 | Average warehouse fulfillment duration by product |

The datasets cover January 2015 to December 2017. A shared **Products** dimension connects the three datasets while preserving their different levels of detail.

**Dataset Source🔗:** Originally obtained from the GitHub repository of [hoshigan](https://github.com/hoshigan/Supply-Chain-Analytic---Just-In-Time-Company).

## Data Model

The relational model connects the datasets through a central
**Products** table.

-   Products → Orders & Shipments: One-to-many
-   Products → Inventory: One-to-many
-   Products → Fulfillment: One-to-one

![Supply Chain Entity Relationship
Diagram](Documentation/Supply_Chain_Dataset_ERD.jpg)

## Project Workflow

1.  **Excel:** Explored the datasets and performed preliminary analysis.
2.  **Python:** Cleaned and validated the data, then performed
    exploratory data analysis.
3.  **SQL Server:** Designed the relational database, loaded the data,
    and developed 23 analytical queries.
4.  **Power BI:** Built the data model, created DAX measures, and
    developed three interactive dashboards.
5.  **Documentation:** Reviewed the findings and prepared business
    recommendations.

## Power BI Dashboards

### 1. Supply Chain Performance Overview

**Purpose:** High-level view of sales, profit, customer, and order performance.

**KPIs:** Total Sales, Total Profit, Profit Margin, Average Order Value, Total Orders, Total Customers.

**Visuals:** Monthly Sales and Profit Trend; Sales by Department; Sales by Customer Market.

**Slicers:** Order Year, Customer Market, Product Department.

![Supply Chain Performance
Overview](Dashboards/supply_chain_performance_overview.png)

### 2. Inventory Analysis

**Purpose:** Explore recorded inventory quantities, monthly inventory patterns, zero-inventory records, and calculated inventory cost.

**KPIs:** Total Inventory Quantity, Total Inventory Cost, Zero-Inventory Records.

**Visuals:** Monthly Inventory Trend; Top Products by Inventory Quantity; Products with the Most Zero-Inventory Records; Top Products by Inventory Cost.

**Slicers:** Year, Product.

![Inventory
Analysis](Dashboards/inventory_analysis.png)

### 3. Fulfillment & Shipping Analysis

**Purpose:** Review shipment-mode distribution, order-to-shipment date intervals, and product-level warehouse fulfillment durations.

**KPIs:** Average Warehouse Fulfillment Days, Review Required Records, Valid Date Records, Total Orders.

**Visuals:** Order Distribution by Shipment Mode; Total Orders by Shipment Mode; Order-to-Shipment Date Interval Categories; Products with the Longest Average Warehouse Fulfillment Times.

**Slicers:** Order Year, Shipment Mode.

![Fulfillment and Shipping
Analysis](Dashboards/fulfillment_and_shipment_analysis.png)

### Dashboard interpretation notes
- Order-to-shipment interval is not actual delivery time.
- Fulfillment data contains product-level average warehouse fulfillment durations, not individual order delivery durations.
- Shipment days represent scheduled durations, not observed delivery performance.
- Zero-inventory records do not, by themselves, confirm stockouts.

## Key Business Findings

### 1. Sales contribution is concentrated in a small number of departments
Fan Shop generated approximately **$2.93 million** in sales and Apparel approximately **$1.34 million**. Together they contributed approximately **69.2% of total sales**.

**Implication:** Monitor the performance of these major contributors while assessing other departments for potential growth opportunities.

### 2. Highest sales contribution and highest profit margin are not the same
Fan Shop recorded the highest department sales and profit. Golf had a profit margin of approximately **81.34%**, Footwear **79.52%**, and Fan Shop **55.93%**.

**Implication:** Assess departments using both total profit contribution and profit margin, not sales alone.

### 3. Customer-market performance varies by metric
LATAM recorded the highest sales at approximately **$1.81 million**. Europe had the highest customer count (**2,985**) and order count (**3,268**). Africa had the highest average order value at approximately **$597.49**, despite having the lowest total sales among the listed markets.

**Implication:** Consider sales, order volume, customer count, and average order value together when evaluating markets.

### 4. Sales and order performance declined in 2017
Sales declined approximately **16.17%** in 2017 compared with 2016; orders declined approximately **8.32%**. Average order value declined from approximately **$430.31** in 2016 to **$393.38** in 2017. Monthly sales fell from approximately **$200,518** in September 2017 to **$96,605** in October 2017.

**Implication:** Investigate product mix, order quantity, pricing, discounts, departments, and markets. The analysis does not establish the cause.

### 5. Inventory quantity is concentrated among a few products
The three highest recorded inventory quantities were Perfect Fitness Perfect Rip Deck (**14,481**), Nike Men's Dri-FIT Victory Golf Polo (**10,706**), and O'Brien Men's Neoprene Life Vest (**9,617**). Together they represented approximately **49%** of recorded inventory quantity.

**Implication:** Review inventory concentration alongside product sales and demand patterns.

### 6. Recorded inventory declined sharply in the final quarter of 2017
December 2016 had the highest monthly recorded inventory quantity (**2,843**). Inventory declined through much of the final quarter of 2017, with November recording the lowest quantity (**352**). Sales also declined during part of this period, but the analysis does not establish a causal relationship.

### 7. Zero-inventory records are frequent
**2,526 of 4,200** product-month records (**60.14%**) had a recorded inventory quantity of zero. Eight products had zero inventory in 34 of their 35 recorded months.

**Implication:** Compare repeated zero records with sales, stock availability, replenishment history, and product lifecycle information before classifying them as stockouts or discontinued items.

### 8. Calculated inventory cost is concentrated
The three highest calculated inventory-cost products were Perfect Fitness Perfect Rip Deck (**$18,517.72**), Nike Men's Dri-FIT Victory Golf Polo (**$14,407.06**), and O'Brien Men's Neoprene Life Vest (**$11,989.78**). Together they represented approximately **51.9%** of calculated inventory cost.

**Implication:** Monitor these products' inventory quantities and sales patterns. Calculated inventory cost is not total holding or storage cost.

### 9. Standard Class is the most frequently used shipment mode
Standard Class accounted for **6,457 orders** (approximately **58.3%**); Same Day accounted for **713 orders** (approximately **6.4%**). The dataset lists scheduled durations of one day for First Class, two for Second Class, three for Same Day, and four for Standard Class. The Same Day scheduled-duration value is unusual and should be validated.

### 10. Some order and shipment dates require review
**2,735 of 30,871** order-item records (**8.86%**) had shipment dates earlier than order dates. They were flagged for review and their original dates were preserved.

**Implication:** Include date-validation checks in future data pipelines to reduce misleading order-to-shipment reporting.

### 11. Warehouse fulfillment duration varies by product
Average product-level warehouse fulfillment duration was approximately **5.33 days**, with product averages ranging from **1 to 9.9 days**. Nike Kids' Grade School KD VI Basketball Shoe and Titleist Pro V1x had the highest recorded average, at **9.9 days** each.

**Implication:** Products with longer averages may warrant further operational review. The available data does not establish why their averages are higher.

## Recommendations

1. Monitor department sales, profit, and profit margin together.
2. Investigate the 2017 decline across product mix, order quantities, discounts, pricing, departments, and customer markets.
3. Compare inventory concentration and calculated inventory cost with product sales patterns before making allocation decisions.
4. Validate repeated zero-inventory records against stock availability, replenishment history, and product lifecycle information.
5. Strengthen date validation to identify shipment dates earlier than order dates.
6. Review products with longer average warehouse fulfillment durations using additional operational information.
7. Validate scheduled shipping values, particularly the duration recorded for Same Day shipments.

These are recommendations for further investigation; they are not claims that operational changes have been implemented or that the causes of the observed patterns have been proven.

## Limitations

- Results are limited to the fields and time period available in the supplied datasets.
- The project is descriptive and diagnostic; it does not forecast future demand.
- Inventory is recorded as monthly product-level snapshots, not a complete transaction-level movement history.
- Zero inventory does not confirm a stockout, discontinued product, or lost sale.
- Inventory cost is calculated as quantity multiplied by unit cost; it excludes holding and storage expenses.
- Order-to-shipment interval is not actual delivery time.
- Shipment days are scheduled durations, not observed delivery durations.
- Fulfillment contains product-level averages, not individual order processing times.
- The available data does not establish the causes of sales declines, inventory patterns, date anomalies, or fulfillment variation.
- Replenishment records, safety-stock rules, supplier lead times, and stock availability at order time are not available.

## Author

**Shivangi**
