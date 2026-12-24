-- ============================================================================
-- SECTION 10 — ADVANCED INDEXING ARCHITECTURE AT SCALE (Day10.sql)
-- ============================================================================
USE PracticeSalesDB;
GO

-- ============================================================================
-- Exercise 30: Filtered Index for Active/Pending Workflow Queues
-- ============================================================================
CREATE NONCLUSTERED INDEX IX_SalesOrders_PendingOnly
ON dbo.SalesOrders (OrderDate, CustomerID)
INCLUDE (OrderNumber, TotalAmount)
WHERE OrderStatus = 'Pending';
GO

SELECT OrderNumber, CustomerID, OrderDate, TotalAmount
FROM dbo.SalesOrders
WHERE OrderStatus = 'Pending'
  AND OrderDate >= DATEADD(DAY, -30, GETDATE());

-- ============================================================================
-- Exercise 31: Nonclustered Columnstore Index (NCCI) for Real-Time Analytics
-- ============================================================================
CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_SalesOrders_Analytics
ON dbo.SalesOrders (
    OrderDate,
    CustomerID,
    ProductID,
    Quantity,
    TotalAmount,
    OrderStatus
);
GO

SET STATISTICS IO, TIME ON;

SELECT
    YEAR(OrderDate) AS SalesYear,
    MONTH(OrderDate) AS SalesMonth,
    OrderStatus,
    COUNT_BIG(*) AS TotalOrders,
    SUM(TotalAmount) AS GrossRevenue,
    AVG(TotalAmount) AS AvgOrderValue
FROM dbo.SalesOrders
GROUP BY YEAR(OrderDate), MONTH(OrderDate), OrderStatus
ORDER BY SalesYear DESC, SalesMonth DESC;

SET STATISTICS IO, TIME OFF;
GO
