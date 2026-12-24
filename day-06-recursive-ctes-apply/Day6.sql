-- ============================================================================
-- SECTION 6 — RECURSIVE CTEs, CROSS APPLY & GAPS AND ISLANDS (Day6.sql)
-- ============================================================================
USE PracticeSalesDB;
GO

-- ============================================================================
-- Exercise 21: Build a full organizational hierarchy path using a Recursive CTE
-- ============================================================================
WITH OrgChart AS (
    -- Anchor: Top-level CEO (ManagerId IS NULL)
    SELECT
        EmployeeId,
        EmployeeName,
        ManagerId,
        JobTitle,
        0 AS HierarchyLevel,
        CAST(EmployeeName AS NVARCHAR(1000)) AS ReportingPath
    FROM dbo.Employees
    WHERE ManagerId IS NULL

    UNION ALL

    -- Recursive Member: Direct reports
    SELECT
        e.EmployeeId,
        e.EmployeeName,
        e.ManagerId,
        e.JobTitle,
        oc.HierarchyLevel + 1,
        CAST(oc.ReportingPath + N' -> ' + e.EmployeeName AS NVARCHAR(1000))
    FROM dbo.Employees e
    INNER JOIN OrgChart oc ON e.ManagerId = oc.EmployeeId
)
SELECT TOP (50)
    EmployeeId,
    EmployeeName,
    JobTitle,
    HierarchyLevel,
    ReportingPath
FROM OrgChart
ORDER BY HierarchyLevel, EmployeeId
OPTION (MAXRECURSION 100);

-- ============================================================================
-- Exercise 22: Fetch the top 3 most recent orders per VIP customer (CROSS APPLY)
-- ============================================================================
SELECT
    c.CustomerID,
    c.FirstName + N' ' + c.LastName AS CustomerName,
    c.City,
    RecentOrders.OrderNumber,
    RecentOrders.OrderDate,
    RecentOrders.TotalAmount
FROM dbo.Customers c
CROSS APPLY (
    SELECT TOP (3)
        so.OrderNumber,
        so.OrderDate,
        so.TotalAmount
    FROM dbo.SalesOrders so
    WHERE so.CustomerID = c.CustomerID
    ORDER BY so.OrderDate DESC
) AS RecentOrders
WHERE c.Segment = 'VIP'
ORDER BY c.CustomerID, RecentOrders.OrderDate DESC;

-- ============================================================================
-- Exercise 23: Gaps and Islands — Find consecutive order days per customer
-- ============================================================================
WITH DistinctOrderDays AS (
    SELECT DISTINCT
        CustomerID,
        CAST(OrderDate AS DATE) AS OrderDay
    FROM dbo.SalesOrders
    WHERE CustomerID <= 100
),
IslandGroups AS (
    SELECT
        CustomerID,
        OrderDay,
        DATEADD(DAY, -ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDay), OrderDay) AS IslandKey
    FROM DistinctOrderDays
)
SELECT
    CustomerID,
    MIN(OrderDay) AS StreakStart,
    MAX(OrderDay) AS StreakEnd,
    COUNT(*) AS ConsecutiveDays
FROM IslandGroups
GROUP BY CustomerID, IslandKey
HAVING COUNT(*) >= 3
ORDER BY ConsecutiveDays DESC, CustomerID;
GO
