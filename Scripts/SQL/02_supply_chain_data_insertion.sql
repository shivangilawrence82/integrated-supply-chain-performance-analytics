
/*
=========================================================
PROJECT: Supply Chain Performance & Operations Analysis
FILE: 02_supply_chain_data_insertion.sql

PURPOSE:
Transfer the cleaned CSV data from staging tables
into the final relational database tables.

STAGING TABLES:
1. ProductInventoryStaging
2. OrdersAndShipmentsStaging
3. FulfillmentStaging

FINAL TABLES:
1. Products
2. OrdersAndShipments
3. Inventory
4. Fulfillment

DATA INTEGRATION APPROACH:
- Import cleaned CSV files into staging tables.
- Populate the Products master table.
- Match ProductName to ProductID.
- Insert records into the final tables.
- Perform record count and integrity validation.

IMPORTANT:
The staging tables must already exist and contain
the imported cleaned datasets before running this script.

Run the insertion statements only once on an empty
set of final tables. Re-running them on populated tables
can cause primary key or unique constraint errors.
=========================================================
*/


-- =====================================================
-- SECTION 1: SELECT DATABASE
-- =====================================================

USE SupplyChainDB;
GO


-- =====================================================
-- SECTION 2: VERIFY INVENTORY STAGING DATA
-- =====================================================

-- Check the total number of records imported
-- into the inventory staging table.

SELECT COUNT(*) AS TotalInventoryStagingRecords
FROM ProductInventoryStaging;
GO

-- Preview the first 10 records to inspect
-- the imported inventory data.

SELECT TOP 10 *
FROM ProductInventoryStaging;
GO


-- =====================================================
-- SECTION 3: POPULATE PRODUCTS MASTER TABLE
-- =====================================================

/*
The source datasets contain ProductName rather than
ProductID.

To establish relationships between the final tables,
we first populate the Products master table with
distinct product names from the inventory staging table.

ProductID is automatically generated through IDENTITY.
*/

INSERT INTO Products (ProductName)
SELECT DISTINCT Product_Name
FROM ProductInventoryStaging;
GO


-- Verify the number of distinct products inserted.
-- Expected result: 118.

SELECT COUNT(*) AS TotalProducts
FROM Products;
GO

-- Display the generated ProductIDs and product names.
-- These IDs will be used when populating the other tables.

SELECT *
FROM Products
ORDER BY ProductID;
GO


-- =====================================================
-- SECTION 4: VERIFY ORDERS AND SHIPMENTS STAGING DATA
-- =====================================================

-- Check the number of records imported into
-- the OrdersAndShipments staging table.
-- Expected result: 30,871.

SELECT COUNT(*) AS TotalOrdersStagingRecords
FROM OrdersAndShipmentsStaging;
GO

-- Preview the first 10 staging records.

SELECT TOP 10 *
FROM OrdersAndShipmentsStaging;
GO

-- Inspect the staging table's column names and data types.
-- This helps confirm that the imported structure is correct.

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'OrdersAndShipmentsStaging'
ORDER BY ORDINAL_POSITION;
GO


-- =====================================================
-- SECTION 5: INSERT ORDERS AND SHIPMENTS DATA
-- =====================================================

/*
The staging table contains Product_Name, whereas the
final OrdersAndShipments table uses ProductID.

An INNER JOIN with Products matches each product name
to its generated ProductID.

The remaining columns are transferred from the staging
table into the final table.

The four derived date-related fields are also preserved:
- Order_Date
- Shipment_Date
- Order_to_Shipment_Days
- Date_Anomaly
*/

INSERT INTO OrdersAndShipments (
    OrderItemID,
    OrderID,
    OrderYearMonth,
    OrderYear,
    OrderMonth,
    OrderDay,
    OrderTime,
    OrderQuantity,
    ProductID,
    ProductDepartment,
    ProductCategory,
    CustomerID,
    CustomerMarket,
    CustomerRegion,
    CustomerCountry,
    WarehouseCountry,
    ShipmentYear,
    ShipmentMonth,
    ShipmentDay,
    ShipmentMode,
    ShipmentDaysScheduled,
    GrossSales,
    Discount,
    Profit,
    OrderDate,
    ShipmentDate,
    OrderToShipmentDays,
    DateAnomaly
)
SELECT
    S.Order_Item_ID,
    S.Order_ID,
    S.Order_YearMonth,
    S.Order_Year,
    S.Order_Month,
    S.Order_Day,
    S.Order_Time,
    S.Order_Quantity,
    P.ProductID,
    S.Product_Department,
    S.Product_Category,
    S.Customer_ID,
    S.Customer_Market,
    S.Customer_Region,
    S.Customer_Country,
    S.Warehouse_Country,
    S.Shipment_Year,
    S.Shipment_Month,
    S.Shipment_Day,
    S.Shipment_Mode,
    S.Shipment_Days_Scheduled,
    S.Gross_Sales,
    S.Discount,
    S.Profit,
    S.Order_Date,
    S.Shipment_Date,
    S.Order_to_Shipment_Days,
    S.Date_Anomaly
FROM OrdersAndShipmentsStaging AS S

-- Match each staging product to its ProductID.
INNER JOIN Products AS P
    ON S.Product_Name = P.ProductName;
GO


-- Verify the number of records inserted
-- into the final OrdersAndShipments table.
-- Expected result: 30,871.

SELECT COUNT(*) AS TotalOrderRecords
FROM OrdersAndShipments;
GO


-- =====================================================
-- SECTION 6: VERIFY FULFILLMENT STAGING DATA
-- =====================================================

-- Check the number of records imported into
-- the fulfillment staging table.
-- Expected result: 118.

SELECT COUNT(*) AS TotalFulfillmentStagingRecords
FROM FulfillmentStaging;
GO

-- Inspect the column names and data types
-- in the fulfillment staging table.

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'FulfillmentStaging'
ORDER BY ORDINAL_POSITION;
GO


-- =====================================================
-- SECTION 7: INSERT FULFILLMENT DATA
-- =====================================================

/*
The Fulfillment staging table contains Product_Name.

The final Fulfillment table uses ProductID.

An INNER JOIN matches each product name to its
corresponding ProductID before inserting the fulfillment
time into the final table.
*/

INSERT INTO Fulfillment (
    ProductID,
    WarehouseOrderFulfillmentDays
)
SELECT
    P.ProductID,
    S.Warehouse_Order_Fulfillment_days
FROM FulfillmentStaging AS S

-- Match staging product names with the Products table.
INNER JOIN Products AS P
    ON S.Product_Name = P.ProductName;
GO


-- Verify the number of records inserted
-- into the final Fulfillment table.
-- Expected result: 118.

SELECT COUNT(*) AS TotalFulfillmentRecords
FROM Fulfillment;
GO


-- =====================================================
-- SECTION 8: VERIFY INVENTORY STAGING STRUCTURE
-- =====================================================

-- Inspect the inventory staging table's column names
-- and data types before transferring its records.

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ProductInventoryStaging'
ORDER BY ORDINAL_POSITION;
GO


-- =====================================================
-- SECTION 9: INSERT INVENTORY DATA
-- =====================================================

/*
The inventory dataset contains monthly records
for each product.

Product_Name is matched to ProductID in the Products
master table.

The following fields are transferred:
- ProductID
- YearMonth
- WarehouseInventory
- InventoryCostPerUnit

The composite primary key in Inventory ensures that
each product has only one record per month.
*/

INSERT INTO Inventory (
    ProductID,
    YearMonth,
    WarehouseInventory,
    InventoryCostPerUnit
)
SELECT
    P.ProductID,
    S.Year_Month,
    S.Warehouse_Inventory,
    S.Inventory_Cost_Per_Unit
FROM ProductInventoryStaging AS S

-- Match each inventory product to its ProductID.
INNER JOIN Products AS P
    ON S.Product_Name = P.ProductName;
GO


-- Verify the number of records inserted
-- into the final Inventory table.
-- Expected result: 4,200.

SELECT COUNT(*) AS TotalInventoryRecords
FROM Inventory;
GO


-- =====================================================
-- SECTION 10: FINAL TABLE RECORD COUNT VALIDATION
-- =====================================================

/*
Check the total number of records in all four
final database tables.

Expected results:
Products             : 118
OrdersAndShipments   : 30,871
Inventory            : 4,200
Fulfillment          : 118
*/

SELECT
    'Products' AS TableName,
    COUNT(*) AS TotalRecords
FROM Products

UNION ALL

SELECT
    'OrdersAndShipments',
    COUNT(*)
FROM OrdersAndShipments

UNION ALL

SELECT
    'Inventory',
    COUNT(*)
FROM Inventory

UNION ALL

SELECT
    'Fulfillment',
    COUNT(*)
FROM Fulfillment;
GO


-- =====================================================
-- SECTION 11: REFERENTIAL INTEGRITY VALIDATION
-- =====================================================

/*
Check whether any staging records contain product names
that do not have a matching entry in Products.

A LEFT JOIN identifies unmatched records.
If ProductID is NULL, no matching product was found.

Expected result:
All three source tables should return 0 unmatched records.
*/

-- Check unmatched products in OrdersAndShipments.
SELECT
    'OrdersAndShipments' AS SourceTable,
    COUNT(*) AS UnmatchedRecords
FROM OrdersAndShipmentsStaging AS S
LEFT JOIN Products AS P
    ON S.Product_Name = P.ProductName
WHERE P.ProductID IS NULL

UNION ALL

-- Check unmatched products in Inventory.
SELECT
    'Inventory',
    COUNT(*)
FROM ProductInventoryStaging AS S
LEFT JOIN Products AS P
    ON S.Product_Name = P.ProductName
WHERE P.ProductID IS NULL

UNION ALL

-- Check unmatched products in Fulfillment.
SELECT
    'Fulfillment',
    COUNT(*)
FROM FulfillmentStaging AS S
LEFT JOIN Products AS P
    ON S.Product_Name = P.ProductName
WHERE P.ProductID IS NULL;
GO


-- =====================================================
-- SECTION 12: INVENTORY COMPOSITE KEY VALIDATION
-- =====================================================

/*
The Inventory table uses a composite primary key:
ProductID + YearMonth.

This query checks whether any duplicate product-month
combinations exist.

Expected result:
No rows should be returned.

An empty result confirms that no duplicate combinations
were found.
*/

SELECT
    ProductID,
    YearMonth,
    COUNT(*) AS DuplicateCount
FROM Inventory
GROUP BY
    ProductID,
    YearMonth
HAVING COUNT(*) > 1;
GO


-- =====================================================
-- SECTION 13: DATE ANOMALY VALIDATION
-- =====================================================

/*
Verify that the date anomaly classifications from
the Python cleaning stage were preserved during
the transfer into OrdersAndShipments.

The DateAnomaly field contains:
- Valid
- Review Required

Expected results:
Valid           : 28,136
Review Required : 2,735
*/

SELECT
    DateAnomaly,
    COUNT(*) AS TotalRecords
FROM OrdersAndShipments
GROUP BY DateAnomaly
ORDER BY DateAnomaly;
GO


-- =====================================================
-- END OF DATA INSERTION AND VALIDATION SCRIPT
-- =====================================================
