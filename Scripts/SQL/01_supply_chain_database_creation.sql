
/*
=========================================================
PROJECT: Supply Chain Performance & Operations Analysis
FILE: 01_supply_chain_database_creation.sql

PURPOSE:
Create the SupplyChainDB database and its four final
relational tables.

TABLES CREATED:
1. Products
2. OrdersAndShipments
3. Inventory
4. Fulfillment

DATABASE DESIGN:
- Products acts as the master table.
- OrdersAndShipments has a many-to-one relationship
  with Products.
- Inventory has a many-to-one relationship with Products.
- Fulfillment has a one-to-one relationship with Products.

NOTE:
This script is intended for initial database setup.
Do not execute it again on an existing database with
these tables already created.
=========================================================
*/


-- =====================================================
-- SECTION 1: CREATE DATABASE
-- =====================================================

-- Create the database that will store the project data.
CREATE DATABASE SupplyChainDB;
GO


-- Select SupplyChainDB as the active database.
USE SupplyChainDB;
GO

-- Confirm that the correct database is selected.
SELECT DB_NAME() AS CurrentDatabase;
GO


-- =====================================================
-- SECTION 2: CREATE PRODUCTS MASTER TABLE
-- =====================================================

/*
The Products table stores each distinct product.

ProductID:
- Automatically generated unique identifier.
- Used as the primary key.

ProductName:
- Stores the product name from the source datasets.
- Must be unique and cannot be NULL.

This table acts as the parent table for the
OrdersAndShipments, Inventory, and Fulfillment tables.
*/

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(255) NOT NULL UNIQUE
);
GO


-- =====================================================
-- SECTION 3: CREATE ORDERS AND SHIPMENTS TABLE
-- =====================================================

/*
This table stores order-item-level information,
including sales, customer, product, and shipment details.

Primary Key:
- OrderItemID uniquely identifies each order item.

Foreign Key:
- ProductID references the Products master table.

Date-related fields:
- OrderDate stores the order date.
- ShipmentDate stores the shipment date.
- OrderToShipmentDays stores the calculated interval.
- DateAnomaly stores the date validation status.

The date anomaly fields are retained from the Python
data-cleaning stage for further analysis.
*/

CREATE TABLE OrdersAndShipments (
    OrderItemID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    OrderYearMonth INT,
    OrderYear INT,
    OrderMonth INT,
    OrderDay INT,
    OrderTime NVARCHAR(20),
    OrderQuantity INT,

    ProductID INT NOT NULL,

    ProductDepartment NVARCHAR(100),
    ProductCategory NVARCHAR(150),

    CustomerID INT,
    CustomerMarket NVARCHAR(100),
    CustomerRegion NVARCHAR(100),
    CustomerCountry NVARCHAR(100),

    WarehouseCountry NVARCHAR(100),

    ShipmentYear INT,
    ShipmentMonth INT,
    ShipmentDay INT,
    ShipmentMode NVARCHAR(50),
    ShipmentDaysScheduled INT,

    GrossSales DECIMAL(18,2),
    Discount DECIMAL(5,2),
    Profit DECIMAL(18,2),

    OrderDate DATE,
    ShipmentDate DATE,
    OrderToShipmentDays INT,
    DateAnomaly NVARCHAR(50),

    -- Link each order item to its corresponding product.
    CONSTRAINT FK_OrdersAndShipments_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);
GO


-- =====================================================
-- SECTION 4: CREATE INVENTORY TABLE
-- =====================================================

/*
This table stores monthly inventory information
at the product-month level.

Primary Key:
- Composite key consisting of ProductID and YearMonth.
- Ensures that each product has only one inventory
  record for a particular month.

Foreign Key:
- ProductID references the Products master table.

InventoryCostPerUnit stores the inventory cost per unit.
*/

CREATE TABLE Inventory (
    ProductID INT NOT NULL,
    YearMonth INT NOT NULL,
    WarehouseInventory INT,
    InventoryCostPerUnit DECIMAL(18,5),

    -- Ensure one record per product for each month.
    CONSTRAINT PK_Inventory
        PRIMARY KEY (ProductID, YearMonth),

    -- Link inventory records to the Products table.
    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);
GO


-- =====================================================
-- SECTION 5: CREATE FULFILLMENT TABLE
-- =====================================================

/*
This table stores the average warehouse order
fulfillment time for each product.

Primary Key:
- ProductID uniquely identifies each product.

Foreign Key:
- ProductID references the Products master table.

Each product has one fulfillment-time record.
*/

CREATE TABLE Fulfillment (
    ProductID INT NOT NULL,
    WarehouseOrderFulfillmentDays DECIMAL(5,2),

    CONSTRAINT PK_Fulfillment
        PRIMARY KEY (ProductID),

    CONSTRAINT FK_Fulfillment_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);
GO


-- =====================================================
-- SECTION 6: VERIFY DATABASE TABLES
-- =====================================================

-- Display all user-created tables in SupplyChainDB.
SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

/*
EXPECTED TABLES:
1. Fulfillment
2. Inventory
3. OrdersAndShipments
4. Products

Successful execution confirms that the four final
database tables have been created.
*/
