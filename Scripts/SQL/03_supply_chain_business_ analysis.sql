-- ==========================================================
-- SUPPLY CHAIN PERFORMANCE & OPERATIONS ANALYSIS
-- SQL Analysis Script
-- Database: SupplyChainDB
--
-- Purpose:
-- Analyze sales, profitability, customers, shipping,
-- inventory and warehouse fulfillment performance.
--
-- Interpretation notes:
-- 1. Insights are based on the executed query results for this project.
-- 2. Order-to-shipment intervals are not delivery-time measures.
-- 3. Zero-inventory observations do not independently confirm stockouts.
-- 4. Inventory is recorded at product-month level. Avoid joining it to
--   order-item records by ProductID alone when aggregating sales, as
--   this can multiply rows.
-- ==========================================================

USE SupplyChainDB;

-- ==========================================
-- 1. OVERALL SUPPLY CHAIN BUSINESS PERFORMANCE
-- ==========================================

SELECT
    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    COUNT(OrderItemID) AS Total_Order_Items,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CustomerID) AS Total_Customers,

    CAST(
        SUM(GrossSales) * 1.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments;

-- KEY INSIGHTS:
-- 1. Total sales were approximately $6.18 million, with total profit of
--   approximately $3.99 million.
-- 2. The dataset contains 30,871 order items, 11,072 unique orders,
--   and 7,987 unique customers.
-- 3. Average Order Value (AOV) is approximately $558.30.
-- 4. The calculated profit margin is 64.62%, based on GrossSales and Profit.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 2. YEARLY SALES AND PROFIT PERFORMANCE
-- ==========================================

SELECT
    YEAR(OrderDate) AS Sales_Year,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments

GROUP BY YEAR(OrderDate)

ORDER BY Sales_Year;

-- KEY INSIGHTS:
-- 1. 2016 was the strongest year, with sales of approximately $2.21 million.
-- 2. Sales declined by 16.17% in 2017 versus 2016; profit declined by
--   19.22% and order count by 8.32%.
-- 3. Profit margin fell from 65.33% in 2016 to 62.96% in 2017,
--   a decrease of 2.37 percentage points.
-- 4. The data shows the decline but does not establish its cause.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 3. MONTHLY SALES PERFORMANCE
-- ==========================================

SELECT
    YEAR(OrderDate) AS Sales_Year,

    MONTH(OrderDate) AS Sales_Month,

    DATENAME(MONTH, OrderDate) AS Month_Name,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    COUNT(DISTINCT OrderID) AS Total_Orders

FROM OrdersAndShipments

GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate),
    DATENAME(MONTH, OrderDate)

ORDER BY
    Sales_Year,
    Sales_Month;

-- KEY INSIGHTS:
-- 1. Monthly sales were generally stable throughout 2015 and 2016.
-- 2. August 2016 had the highest monthly sales, approximately $203,949.
-- 3. Sales fell from approximately $200,518 in September 2017 to
--   $96,605 in October and $46,069 in December.
-- 4. The cause of the late-2017 decline is not established by this query.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 4. TOP 10 PRODUCTS BY SALES
-- ==========================================

SELECT TOP 10
    P.ProductName,

    SUM(O.GrossSales) AS Total_Sales,

    SUM(O.Profit) AS Total_Profit,

    SUM(O.OrderQuantity) AS Total_Quantity_Sold,

    COUNT(DISTINCT O.OrderID) AS Total_Orders

FROM OrdersAndShipments O

INNER JOIN Products P
    ON O.ProductID = P.ProductID

GROUP BY
    P.ProductName

ORDER BY
    Total_Sales DESC;

-- KEY INSIGHTS:
-- 1. Field & Stream Sportsman 16 Gun Fire Safe led sales at approximately
--   $1,151,200.
-- 2. Perfect Fitness Perfect Rip Deck ranked second ($777,120), followed
--   by Diamondback Women's Serene Classic Comfort Bike ($728,100).
-- 3 The top three products contributed approximately 43% of total sales.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 5. TOP 10 PRODUCTS BY PROFIT
-- ==========================================

SELECT TOP 10
    P.ProductName,

    SUM(O.GrossSales) AS Total_Sales,

    SUM(O.Profit) AS Total_Profit,

    CAST(
        SUM(O.Profit) * 100.0 /
        NULLIF(SUM(O.GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments O

INNER JOIN Products P
    ON O.ProductID = P.ProductID

GROUP BY
    P.ProductName

ORDER BY
    Total_Profit DESC;

-- KEY INSIGHTS:
-- 1. Perfect Fitness Perfect Rip Deck generated the highest profit
--   (approximately $630,924).
-- 2. Field & Stream Sportsman 16 Gun Fire Safe ranked second ($575,600),
--   followed by Nike Men's Free 5.0+ Running Shoe ($520,870).
-- 3. The products leading in profit are not necessarily those leading
--   in sales, so both measures provide useful perspectives.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 6. BOTTOM 10 PRODUCTS BY SALES
-- ==========================================

SELECT TOP 10
    P.ProductName,

    SUM(O.GrossSales) AS Total_Sales,

    SUM(O.Profit) AS Total_Profit,

    SUM(O.OrderQuantity) AS Total_Quantity_Sold,

    COUNT(DISTINCT O.OrderID) AS Total_Orders

FROM OrdersAndShipments O

INNER JOIN Products P
    ON O.ProductID = P.ProductID

GROUP BY
    P.ProductName

ORDER BY
    Total_Sales ASC;

-- KEY INSIGHTS:
-- 1. CDs of rock recorded the lowest sales among the products shown
--   (approximately $693).
-- 2. Other low-sales products include Cleveland Golf Women's 588 RTX CB
--   Satin Chrome ($720) and GoPro HERO3+ Black Edition Camera ($800).
-- 3. Low sales alone do not establish that a product should be discontinued.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 7. SALES AND PROFIT BY PRODUCT CATEGORY
-- ==========================================

SELECT
    ProductCategory,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    SUM(OrderQuantity) AS Total_Quantity_Sold,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments

GROUP BY ProductCategory

ORDER BY Total_Sales DESC;

-- KEY INSIGHTS:
-- 1. Fishing was the highest-sales category ($1,151,200).
-- 2. Cleats and Camping & Hiking were the next two largest categories.
-- 3. The top three categories contributed approximately 43% of total sales.
-- 4. Tennis & Racquet had the highest category profit margin (86.56%),
--    but its sales base was comparatively small ($7,470).

-- Check the actual column names in OrdersAndShipments

SELECT
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OrdersAndShipments'
ORDER BY ORDINAL_POSITION;

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 8. SALES AND PROFIT BY DEPARTMENT
-- ==========================================

SELECT
    ProductDepartment,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    SUM(OrderQuantity) AS Total_Quantity_Sold,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments

GROUP BY ProductDepartment

ORDER BY Total_Sales DESC;

-- KEY INSIGHTS:
-- 1. Fan Shop led departmental sales at approximately $2.93 million,
--   followed by Apparel at approximately $1.34 million.
-- 2. Together, these two departments contributed approximately 69.2%
--   of total sales.
-- 3. The top four departments by profit contributed approximately 94.3%
--   of total profit.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 9. SALES AND PROFIT BY CUSTOMER MARKET
-- ==========================================

SELECT
    CustomerMarket,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CustomerID) AS Total_Customers,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(GrossSales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage

FROM OrdersAndShipments

GROUP BY CustomerMarket

ORDER BY Total_Sales DESC;

-- KEY INSIGHTS:
-- 1. LATAM generated the highest sales and profit (approximately
--   $1.81 million and $1.18 million, respectively).
-- 2. Europe had the most orders (3,268) and customers (2,985).
-- 3. LATAM and Europe together contributed approximately 58.2% of sales.
-- 4.Africa had the lowest total sales among the five markets.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 10. SALES AND PROFIT BY CUSTOMER REGION
-- ==========================================

SELECT
    CustomerRegion,

    SUM(GrossSales) AS Total_Sales,

    SUM(Profit) AS Total_Profit,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    COUNT(DISTINCT CustomerID) AS Total_Customers

FROM OrdersAndShipments

GROUP BY CustomerRegion

ORDER BY Total_Sales DESC;

-- KEY INSIGHTS:
-- 1. Central America recorded the highest regional sales ($1,019,057).
-- 2. Western Europe ranked second ($967,053).
-- 3. Together, these two regions contributed approximately 32.1%
--   of total sales.
-- 4. Central Asia recorded the lowest regional sales ($18,737).

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 11. AVERAGE ORDER VALUE BY CUSTOMER MARKET
-- ==========================================

SELECT
    CustomerMarket,

    SUM(GrossSales) AS Total_Sales,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    CAST(
        SUM(GrossSales) * 1.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value

FROM OrdersAndShipments

GROUP BY CustomerMarket

ORDER BY Average_Order_Value DESC;

-- KEY INSIGHTS:
-- 1. Africa had the highest Average Order Value ($597.49), despite
--   having the lowest total sales among the markets.
-- 2. North America and LATAM followed at $595.30 and $590.52.
-- 3. Pacific Asia had the lowest AOV ($501.60).
-- 4. AOV is average sales per order, not average sales per customer.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 12. CUSTOMER PURCHASING FREQUENCY
-- ==========================================

WITH CustomerOrders AS
(
    -- Count the number of unique orders placed by each customer
    SELECT
        CustomerID,
        COUNT(DISTINCT OrderID) AS Order_Count
    FROM OrdersAndShipments
    GROUP BY CustomerID
),

CustomerSegments AS
(
    -- Classify customers based on their order frequency
    SELECT
        CustomerID,
        Order_Count,

        CASE
            WHEN Order_Count = 1 THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Customer_Type

    FROM CustomerOrders
)

-- Summarize customer segments
SELECT
    CS.Customer_Type,

    COUNT(DISTINCT CS.CustomerID) AS Total_Customers,

    SUM(O.GrossSales) AS Total_Sales,

    CAST(
        SUM(O.GrossSales) * 1.0 /
        NULLIF(COUNT(DISTINCT CS.CustomerID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Sales_Per_Customer

FROM CustomerSegments CS

INNER JOIN OrdersAndShipments O
    ON CS.CustomerID = O.CustomerID

GROUP BY CS.Customer_Type

ORDER BY Total_Customers DESC;

-- KEY INSIGHTS:
-- 1. One-time customers represented 70.51% of customers (5,632 people).
-- 2. Repeat customers represented 29.49% (2,355 people), but generated
--   approximately 52.2% of total sales.
-- 3. Average sales per repeat customer were $1,370.86, compared with
--   $524.34 for one-time customers (about 2.6 times as much).
-- 4. This is average sales per customer, not average order value.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 13. SHIPPING MODE PERFORMANCE
-- ==========================================

SELECT
    ShipmentMode,

    COUNT(OrderItemID) AS Total_Order_Items,

    COUNT(DISTINCT OrderID) AS Total_Orders,

    SUM(GrossSales) AS Total_Sales,

    AVG(CAST(ShipmentDaysScheduled AS DECIMAL(10,2)))
        AS Average_Scheduled_Shipment_Days

FROM OrdersAndShipments

GROUP BY ShipmentMode

ORDER BY Total_Orders DESC;

-- KEY INSIGHTS:
-- 1. Standard Class accounted for approximately 58.3% of order items
--   and generated the highest sales ($3,599,380).
-- 2. Average scheduled duration was 4 days for Standard Class,
--   2 days for Second Class and 1 day for First Class.
-- 3. Same Day showed an average scheduled duration of 3 days, unusual
--   for its label and worth checking against the data definition.
-- 4. Scheduled shipment days are not actual delivery times.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 14. ORDER-TO-SHIPMENT INTERVAL ANALYSIS
-- ==========================================

SELECT
    DateAnomaly,

    COUNT(OrderItemID) AS Total_Order_Items,

    AVG(CAST(OrderToShipmentDays AS DECIMAL(18,2)))
        AS Average_Shipment_Interval_Days,

    MIN(OrderToShipmentDays) AS Minimum_Days,

    MAX(OrderToShipmentDays) AS Maximum_Days

FROM OrdersAndShipments

GROUP BY DateAnomaly

ORDER BY DateAnomaly;

-- KEY INSIGHTS:
-- 1. 28,136 records (91.14%) were Valid; 2,735 (8.86%) required review.
-- 2. Review Required records had negative intervals from -975 to -1 days,
--   meaning the recorded shipment date precedes the order date.
-- 3. Valid records averaged 24.54 days, with a range of 0 to 978 days.
-- 4. This is an order-to-shipment date difference, not delivery time.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 15. VALID ORDER-TO-SHIPMENT INTERVAL GROUPS
-- ==========================================

SELECT
    CASE
        WHEN OrderToShipmentDays = 0 THEN 'Same Day'
        WHEN OrderToShipmentDays BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN OrderToShipmentDays BETWEEN 8 AND 30 THEN '8-30 Days'
        WHEN OrderToShipmentDays BETWEEN 31 AND 90 THEN '31-90 Days'
        WHEN OrderToShipmentDays BETWEEN 91 AND 365 THEN '91-365 Days'
        ELSE 'Above 365 Days'
    END AS Shipment_Interval_Group,

    COUNT(OrderItemID) AS Total_Order_Items,

    CAST(
        COUNT(OrderItemID) * 100.0 /
        SUM(COUNT(OrderItemID)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage_of_Valid_Records

FROM OrdersAndShipments

WHERE DateAnomaly = 'Valid'

GROUP BY
    CASE
        WHEN OrderToShipmentDays = 0 THEN 'Same Day'
        WHEN OrderToShipmentDays BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN OrderToShipmentDays BETWEEN 8 AND 30 THEN '8-30 Days'
        WHEN OrderToShipmentDays BETWEEN 31 AND 90 THEN '31-90 Days'
        WHEN OrderToShipmentDays BETWEEN 91 AND 365 THEN '91-365 Days'
        ELSE 'Above 365 Days'
    END

ORDER BY
    MIN(OrderToShipmentDays);

-- KEY INSIGHTS:
-- 1. 24,548 valid records (87.25%) had an interval of 1–7 days.
-- 2. 882 records (3.13%) had a zero-day interval.
-- 3. 2,254 records (approximately 8.01%) exceeded 30 days.
-- 4. 578 records (2.05%) exceeded 365 days and merit data-quality review.
-- 5. The median is 4 days, compared with the average of 24.54 days,
--   indicating a right-skewed distribution.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 16. INVENTORY OVERVIEW
-- ==========================================

SELECT
    SUM(WarehouseInventory) AS Total_Recorded_Inventory,

    CAST(
        AVG(CAST(WarehouseInventory AS DECIMAL(18,2)))
        AS DECIMAL(18,2)
    ) AS Average_Inventory_Per_Record,

    CAST(
        SUM(WarehouseInventory * InventoryCostPerUnit)
        AS DECIMAL(18,2)
    ) AS Total_Calculated_Inventory_Cost,

    COUNT(*) AS Total_Product_Month_Records,

    SUM(CASE
        WHEN WarehouseInventory = 0 THEN 1
        ELSE 0
    END) AS Zero_Inventory_Records,

    CAST(
        SUM(CASE WHEN WarehouseInventory = 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Zero_Inventory_Percentage

FROM Inventory;

-- KEY INSIGHTS:
-- 1. The table contains 4,200 product-month records and 71,014 total
--   recorded inventory units across those observations.
-- 2. Average inventory was 16.91 units per product-month record.
-- 3. Calculated inventory cost was $86,430.92.
-- 4. 2,526 records (60.14%) showed zero recorded inventory.
-- 5. Zero inventory observations do not independently confirm stockouts.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 17. MONTHLY INVENTORY TREND
-- ==========================================

SELECT
    YearMonth,

    SUM(WarehouseInventory) AS Total_Inventory_Quantity,

    CAST(
        SUM(WarehouseInventory * InventoryCostPerUnit)
        AS DECIMAL(18,2)
    ) AS Total_Inventory_Cost,

    COUNT(*) AS Product_Records,

    SUM(CASE
        WHEN WarehouseInventory = 0 THEN 1
        ELSE 0
    END) AS Zero_Inventory_Records

FROM Inventory

GROUP BY YearMonth

ORDER BY YearMonth;

-- KEY INSIGHTS:
-- 1. December 2016 had the highest monthly recorded inventory (2,843 units).
-- 2. November 2017 had the lowest (352 units).
-- 3. Inventory declined sharply in Q4 2017: 1,890 units in September,
--   597 in October, 352 in November and 394 in December.
-- 4. Zero-inventory records reached 96 in December 2017.
-- 5. The query shows the decline but does not identify its cause.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 18. TOP 10 PRODUCTS BY TOTAL INVENTORY
-- ==========================================

SELECT TOP 10
    P.ProductName,

    SUM(I.WarehouseInventory) AS Total_Recorded_Inventory,

    CAST(
        SUM(I.WarehouseInventory * I.InventoryCostPerUnit)
        AS DECIMAL(18,2)
    ) AS Total_Inventory_Cost,

    COUNT(*) AS Months_Recorded

FROM Inventory I

INNER JOIN Products P
    ON I.ProductID = P.ProductID

GROUP BY P.ProductName

ORDER BY Total_Recorded_Inventory DESC;

-- KEY INSIGHTS:
-- 1. Perfect Fitness Perfect Rip Deck had the highest cumulative
--   recorded inventory (14,481 units).
-- 2. Nike Men's Dri-FIT Victory Golf Polo ranked second (10,706),
--   followed by O'Brien Men's Neoprene Life Vest (9,617).
-- 3. The top three accounted for approximately 49% of total recorded
--   inventory.
-- 4. Bowflex had 35 recorded months rather than 36.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 19. PRODUCTS WITH THE MOST ZERO-INVENTORY MONTHS
-- ==========================================

SELECT TOP 15
    P.ProductName,

    COUNT(*) AS Total_Months_Recorded,

    SUM(CASE
        WHEN I.WarehouseInventory = 0 THEN 1
        ELSE 0
    END) AS Zero_Inventory_Months,

    CAST(
        SUM(CASE
            WHEN I.WarehouseInventory = 0 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Zero_Inventory_Percentage,

    SUM(I.WarehouseInventory) AS Total_Recorded_Inventory

FROM Inventory I

INNER JOIN Products P
    ON I.ProductID = P.ProductID

GROUP BY P.ProductName

ORDER BY
    Zero_Inventory_Months DESC,
    Total_Recorded_Inventory ASC;

-- KEY INSIGHTS:
-- 1. Eight products recorded zero inventory in 34 of 35 observed months
--   (97.14%): GoPro HERO3+, Garmin Approach S4, Diamondback Girls'
--   Clarity 24 Hybrid Bike, Pelican Maverick 100X Kayak, Stiga Master
--   Series ST3100, Diamondback Boys' Insight 24, First aid kit and Toys.
-- 2. Some products have 35 observations rather than 36; consider both
--   the count and percentage when comparing them.
-- 3. These are zero-inventory observations, not confirmed stockouts.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 20. TOP 10 PRODUCTS BY INVENTORY COST
-- ==========================================

SELECT TOP 10
    P.ProductName,

    SUM(I.WarehouseInventory) AS Total_Recorded_Inventory,

    CAST(
        SUM(I.WarehouseInventory * I.InventoryCostPerUnit)
        AS DECIMAL(18,2)
    ) AS Total_Inventory_Cost,

    COUNT(*) AS Months_Recorded

FROM Inventory I

INNER JOIN Products P
    ON I.ProductID = P.ProductID

GROUP BY P.ProductName

ORDER BY Total_Inventory_Cost DESC;

-- KEY INSIGHTS:
-- 1. Perfect Fitness Perfect Rip Deck had the highest calculated
--   inventory cost ($18,517.72).
-- 2. Nike Men's Dri-FIT Victory Golf Polo ranked second ($14,407.06),
--   followed by O'Brien Men's Neoprene Life Vest ($11,989.78).
-- 3. The top three represented approximately 51.9% of total calculated
--   inventory cost.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 21. WAREHOUSE FULFILLMENT OVERVIEW
-- ==========================================

SELECT
    COUNT(*) AS Total_Products,

    CAST(
        AVG(WarehouseOrderFulfillmentDays)
        AS DECIMAL(10,2)
    ) AS Average_Fulfillment_Days,

    CAST(
        MIN(WarehouseOrderFulfillmentDays)
        AS DECIMAL(10,2)
    ) AS Minimum_Fulfillment_Days,

    CAST(
        MAX(WarehouseOrderFulfillmentDays)
        AS DECIMAL(10,2)
    ) AS Maximum_Fulfillment_Days

FROM Fulfillment;

-- KEY INSIGHTS:
-- 1. The fulfillment table covers 118 products.
-- 2. Average warehouse order fulfillment duration was 5.33 days.
-- 3. The minimum was 1 day and the maximum was 9.9 days.
-- 4. These values describe warehouse fulfillment duration, not delivery time.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 22. TOP 10 PRODUCTS BY FULFILLMENT DAYS
-- ==========================================

SELECT TOP 10
    P.ProductName,

    CAST(
        F.WarehouseOrderFulfillmentDays
        AS DECIMAL(10,2)
    ) AS Fulfillment_Days

FROM Fulfillment F

INNER JOIN Products P
    ON F.ProductID = P.ProductID

ORDER BY
    F.WarehouseOrderFulfillmentDays DESC,
    P.ProductName;

-- KEY INSIGHTS:
-- 1. Nike Kids' Grade School KD VI Basketball Shoe and Titleist Pro V1x
--   Golf Balls had the highest fulfillment duration (9.9 days).
-- 2. Elevation Training Mask 2.0 followed at 9.8 days.
-- 3. Nike Men's Free 5.0+ Running Shoe was also a top-selling product
--   and had a relatively high fulfillment duration (9.4 days).
-- 4. This comparison does not establish that sales or inventory cause
--   longer fulfillment durations.

------------------------------------------------------------------------------------------------------------------------------------------------------
-- ==========================================
-- 23. FINAL DATABASE VALIDATION
-- ==========================================

SELECT 'Products' AS Table_Name,
       COUNT(*) AS Total_Records
FROM Products

UNION ALL

SELECT 'OrdersAndShipments',
       COUNT(*)
FROM OrdersAndShipments

UNION ALL

SELECT 'Inventory',
       COUNT(*)
FROM Inventory

UNION ALL

SELECT 'Fulfillment',
       COUNT(*)
FROM Fulfillment;

-- KEY INSIGHTS:
-- 1. All four tables contain the expected record counts: Products (118),
--   OrdersAndShipments (30,871), Inventory (4,200) and Fulfillment (118).
-- 2. The combined record count across these tables is 35,307.
------------------------------------------------------------------------------------------------------------------------------------------------------