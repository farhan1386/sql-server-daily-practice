-- ============================================================================
-- SQL Server Practice Database & 1 Million Records Generator Script
-- ============================================================================
-- Description: Creates a relational e-commerce/sales database (PracticeSalesDB)
--              and populates it with realistic test data including 1,000,000
--              order records using high-speed set-based tally generation.
-- ============================================================================

USE master;
GO

-- Drop database if it already exists for a clean setup
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'PracticeSalesDB')
BEGIN
    ALTER DATABASE PracticeSalesDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PracticeSalesDB;
END
GO

-- Create the database
CREATE DATABASE PracticeSalesDB;
GO

USE PracticeSalesDB;
GO

SET NOCOUNT ON;
GO

-- ============================================================================
-- 1. CREATE TABLES
-- ============================================================================

-- Customers Table (10,000 records)
CREATE TABLE dbo.Customers (
    CustomerID      INT IDENTITY(1,1) NOT NULL,
    FirstName       NVARCHAR(50) NOT NULL,
    LastName        NVARCHAR(50) NOT NULL,
    Email           NVARCHAR(100) NOT NULL,
    City            NVARCHAR(50) NOT NULL,
    StateCode       CHAR(2) NOT NULL,
    Country         NVARCHAR(50) NOT NULL DEFAULT 'India',
    Segment         VARCHAR(20) NOT NULL, -- 'Retail', 'Corporate', 'VIP'
    CreatedDate     DATETIME2(0) NOT NULL,
    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (CustomerID)
);

-- Products Table (500 records)
CREATE TABLE dbo.Products (
    ProductID       INT IDENTITY(1,1) NOT NULL,
    ProductName     NVARCHAR(100) NOT NULL,
    Category        NVARCHAR(50) NOT NULL,
    UnitPrice       DECIMAL(10, 2) NOT NULL,
    StockQuantity   INT NOT NULL,
    IsActive        BIT NOT NULL DEFAULT 1,
    CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (ProductID)
);

-- SalesOrders Table (1,000,000 records)
CREATE TABLE dbo.SalesOrders (
    OrderID         BIGINT IDENTITY(1,1) NOT NULL,
    OrderNumber     VARCHAR(25) NOT NULL,
    CustomerID      INT NOT NULL,
    ProductID       INT NOT NULL,
    OrderDate       DATETIME2(0) NOT NULL,
    Quantity        INT NOT NULL,
    UnitPrice       DECIMAL(10, 2) NOT NULL,
    DiscountPct     DECIMAL(4, 2) NOT NULL,
    TotalAmount     AS (CAST(Quantity * UnitPrice * (1.0 - DiscountPct) AS DECIMAL(12, 2))) PERSISTED,
    OrderStatus     VARCHAR(20) NOT NULL, -- 'Completed', 'Pending', 'Shipped', 'Cancelled'
    PaymentMethod   VARCHAR(20) NOT NULL, -- 'UPI', 'Credit Card', 'Debit Card', 'NetBanking', 'COD'
    CONSTRAINT PK_SalesOrders PRIMARY KEY CLUSTERED (OrderID)
);
GO

-- ============================================================================
-- 2. POPULATE DIMENSION TABLES (CUSTOMERS & PRODUCTS)
-- ============================================================================
PRINT 'Populating Customers (10,000 rows)...';

;WITH
  E1(N) AS (SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL
            SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1),
  E2(N) AS (SELECT 1 FROM E1 a CROSS JOIN E1 b), -- 100
  E4(N) AS (SELECT 1 FROM E2 a CROSS JOIN E2 b), -- 10,000
  Tally(N) AS (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM E4)
INSERT INTO dbo.Customers (FirstName, LastName, Email, City, StateCode, Country, Segment, CreatedDate)
SELECT
    CHOOSE((N % 10) + 1, 'Aarav', 'Vivaan', 'Aditya', 'Vihaan', 'Arjun', 'Ananya', 'Diya', 'Priya', 'Kavya', 'Rohan') AS FirstName,
    CHOOSE(((N / 7) % 10) + 1, 'Sharma', 'Verma', 'Patel', 'Mehta', 'Rathore', 'Singh', 'Gupta', 'Joshi', 'Nair', 'Reddy') AS LastName,
    'customer' + CAST(N AS VARCHAR(10)) + '@example.com' AS Email,
    CHOOSE((N % 8) + 1, 'Jaipur', 'Mumbai', 'Bengaluru', 'Delhi', 'Hyderabad', 'Pune', 'Chennai', 'Ahmedabad') AS City,
    CHOOSE((N % 8) + 1, 'RJ', 'MH', 'KA', 'DL', 'TS', 'MH', 'TN', 'GJ') AS StateCode,
    'India' AS Country,
    CHOOSE((N % 3) + 1, 'Retail', 'Corporate', 'VIP') AS Segment,
    DATEADD(DAY, -(N % 1095), GETDATE()) AS CreatedDate
FROM Tally;
GO

PRINT 'Populating Products (500 rows)...';

;WITH
  E1(N) AS (SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL
            SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1),
  E2(N) AS (SELECT 1 FROM E1 a CROSS JOIN E1 b), -- 100
  E3(N) AS (SELECT TOP 500 ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM E2 a CROSS JOIN E1 b)
INSERT INTO dbo.Products (ProductName, Category, UnitPrice, StockQuantity, IsActive)
SELECT
    CHOOSE((N % 6) + 1, 'Electronics', 'Home & Kitchen', 'Apparel', 'Books', 'Sports', 'Office Supplies')
        + ' Item #' + CAST(N AS VARCHAR(10)) AS ProductName,
    CHOOSE((N % 6) + 1, 'Electronics', 'Home & Kitchen', 'Apparel', 'Books', 'Sports', 'Office Supplies') AS Category,
    CAST(((N * 37) % 5000) + 99.99 AS DECIMAL(10, 2)) AS UnitPrice,
    ((N * 13) % 500) + 10 AS StockQuantity,
    CASE WHEN N % 20 = 0 THEN 0 ELSE 1 END AS IsActive
FROM E3;
GO

-- ============================================================================
-- 3. POPULATE 1,000,000 SALES ORDERS (FAST SET-BASED TALLY CTE)
-- ============================================================================
PRINT 'Populating SalesOrders (1,000,000 rows). Please wait a few seconds...';

;WITH
  E1(N) AS (SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL
            SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1),
  E2(N) AS (SELECT 1 FROM E1 a CROSS JOIN E1 b), -- 100
  E4(N) AS (SELECT 1 FROM E2 a CROSS JOIN E2 b), -- 10,000
  E6(N) AS (SELECT 1 FROM E4 a CROSS JOIN E2 b), -- 1,000,000
  Tally(N) AS (
      SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM E6
  ),
  RandomSeeds AS (
      SELECT
          N,
          ABS(CHECKSUM(NEWID())) AS R1,
          ABS(CHECKSUM(NEWID())) AS R2,
          ABS(CHECKSUM(NEWID())) AS R3,
          ABS(CHECKSUM(NEWID())) AS R4
      FROM Tally
  )
INSERT INTO dbo.SalesOrders WITH (TABLOCK) (
    OrderNumber,
    CustomerID,
    ProductID,
    OrderDate,
    Quantity,
    UnitPrice,
    DiscountPct,
    OrderStatus,
    PaymentMethod
)
SELECT
    'ORD-' + RIGHT('0000000' + CAST(N AS VARCHAR(10)), 7) AS OrderNumber,
    (R1 % 10000) + 1 AS CustomerID,
    (R2 % 500) + 1 AS ProductID,
    DATEADD(SECOND, -(R3 % 94608000), GETDATE()) AS OrderDate,
    (R1 % 10) + 1 AS Quantity,
    CAST(((R2 % 5000) + 100) + ((R3 % 99) / 100.0) AS DECIMAL(10, 2)) AS UnitPrice,
    CHOOSE((N % 5) + 1, 0.00, 0.05, 0.10, 0.15, 0.20) AS DiscountPct,
    CASE (R4 % 5)
        WHEN 0 THEN 'Completed'
        WHEN 1 THEN 'Completed'
        WHEN 2 THEN 'Shipped'
        WHEN 3 THEN 'Pending'
        ELSE 'Cancelled'
    END AS OrderStatus,
    CASE ((R4 / 5) % 5)
        WHEN 0 THEN 'UPI'
        WHEN 1 THEN 'Credit Card'
        WHEN 2 THEN 'Debit Card'
        WHEN 3 THEN 'NetBanking'
        ELSE 'COD'
    END AS PaymentMethod
FROM RandomSeeds;
GO

-- ============================================================================
-- 4. ADD FOREIGN KEYS & NON-CLUSTERED INDEXES FOR TUNING PRACTICE
-- ============================================================================
PRINT 'Adding Foreign Keys and Indexes...';

ALTER TABLE dbo.SalesOrders
ADD CONSTRAINT FK_SalesOrders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID);

ALTER TABLE dbo.SalesOrders
ADD CONSTRAINT FK_SalesOrders_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID);

CREATE NONCLUSTERED INDEX IX_SalesOrders_OrderDate
ON dbo.SalesOrders (OrderDate)
INCLUDE (CustomerID, TotalAmount, OrderStatus);

CREATE NONCLUSTERED INDEX IX_SalesOrders_CustomerID
ON dbo.SalesOrders (CustomerID)
INCLUDE (OrderDate, TotalAmount);
GO

-- ============================================================================
-- 5. VERIFY ROW COUNTS
-- ============================================================================
SELECT 'Customers' AS TableName, COUNT(*) AS [RowCount] FROM dbo.Customers
UNION ALL
SELECT 'Products' AS TableName, COUNT(*) AS [RowCount] FROM dbo.Products
UNION ALL
SELECT 'SalesOrders' AS TableName, COUNT(*) AS [RowCount] FROM dbo.SalesOrders;
GO
