# SQL Server Daily Practice (`T-SQL`)

A daily practice repository documenting my SQL Server (`T-SQL`) solutions, query optimization techniques, and relational database exercises tested against a high-volume practice dataset.

---

## 🗄️ Practice Database Schema (`PracticeSalesDB`)

All queries are built and benchmarked against a custom multi-table SQL Server database populated with over **1.1 million records** using high-speed set-based Tally CTEs:

| Table | Row Count | Description |
| :--- | :---: | :--- |
| `dbo.SalesOrders` | `1,000,000` | E-commerce order transactions spanning 3 years with computed totals & covering indexes |
| `dbo.Employees` | `100,027` | Employee records with manager hierarchies, salary tiers, and intentional edge-case duplicates |
| `dbo.Customers` | `10,000` | Customer profiles across segments (`Retail`, `Corporate`, `VIP`) |
| `dbo.Products` | `500` | Product catalog across 6 categories |
| `dbo.Departments` | `10` | Organizational departments (including empty departments for `LEFT JOIN` testing) |

---

## 📅 Daily Progress Tracker

| Day | Focus Area | Topics Covered | Status |
| :---: | :--- | :--- | :---: |
| **Day 1** | SQL Fundamentals | `MAX()`, `DENSE_RANK()`, Subqueries, `GROUP BY` / `HAVING`, SARGable `LIKE` | ✅ Completed |
| **Day 2** | Joins & Subqueries | `INNER JOIN`, `LEFT JOIN`, `DENSE_RANK()` ties, Correlated `AVG()`, Self-Joins | ✅ Completed |
| **Day 3** | Window Functions | `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, Running Totals (`ROWS`), `LAG()` & `LEAD()` | ✅ Completed |
| **Day 4** | Advanced T-SQL | CTE Deduplication (`DELETE`), Top-N per Group, Stored Procedures, `OFFSET / FETCH` Pagination | ✅ Completed |
| **Day 5** | Performance Tuning | Clustered vs. Nonclustered Indexes, Index Seek/Scan, Key Lookups, SARGability, Query Store | ✅ Completed |
| **Day 6** | Recursive CTEs & Apply | Hierarchical Org Charts (`MAXRECURSION`), `CROSS APPLY` Top-N, Gaps & Islands | ✅ Completed |
| **Day 7** | Batching & Transactions | Chunked `DELETE TOP (N)` (Lock Escalation Prevention), `SET XACT_ABORT ON`, `TRY...CATCH` | ✅ Completed |
| **Day 8** | Execution Plans & Sniffing | Implicit Conversions (`VARCHAR` vs. `NVARCHAR`), Parameter Sniffing (`OPTION (RECOMPILE)`) | ✅ Completed |
| **Day 9** | Concurrency & Locking | Atomic Upserts (`UPDLOCK`, `HOLDLOCK`), Read Committed Snapshot (RCSI), Blocking DMVs | ✅ Completed |
| **Day 10** | Indexing Architecture | Filtered Indexes (`WHERE OrderStatus = 'Pending'`), Nonclustered Columnstore (Batch Mode) | ✅ Completed |

---

## 📂 Repository Structure

```text
├── setup/
│   ├── 01_create_sales_db_1m.sql       # Creates PracticeSalesDB + 1M SalesOrders
│   └── 02_add_hr_tables_100k.sql       # Adds Departments & 100k+ Employees
├── day-01-fundamentals/
│   └── Day1.sql
├── day-02-joins-subqueries/
│   └── Day2.sql
├── day-03-window-functions/
│   └── Day3.sql
├── day-04-advanced-tsql/
│   └── Day4.sql
├── day-05-performance-tuning/
│   └── Day5.sql
├── day-06-recursive-ctes-apply/
│   └── Day6.sql
├── day-07-batching-transactions/
│   └── Day7.sql
├── day-08-execution-plans-sniffing/
│   └── Day8.sql
├── day-09-concurrency-locking/
│   └── Day9.sql
└── day-10-indexing-architecture/
    └── Day10.sql
```

---

## 📝 SQL Server Practice Exercises & Solutions

### Section 1 — SQL Fundamentals

**Find the highest salary**
```sql
SELECT 
    MAX(Salary) AS HighestSalary
FROM 
    Employees
```


**Find the second-highest distinct salary.**
```sql
SELECT MAX(Salary) AS SecondHighestSalary
FROM Employees
WHERE Salary < (SELECT MAX(Salary) FROM Employees);
```

**Exercise 2. Find the third-highest distinct salary.**
```sql
SELECT Salary
FROM (
    SELECT DISTINCT Salary, DENSE_RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
    FROM Employees
) AS Ranked
WHERE SalaryRank = 3;
```
*Expected result: `75000`*

**Exercise 3. Find employees earning more than the average salary.**
```sql
SELECT EmployeeId, EmployeeName, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees);
```

**Exercise 4. Find duplicate salaries.**
```sql
SELECT Salary, COUNT(*) AS EmployeeCount
FROM Employees
GROUP BY Salary
HAVING COUNT(*) > 1;
```
*Expected result: `90000` appears twice.*

**Exercise 5. Find employees whose names start with `'A'`.**
```sql
SELECT *
FROM Employees
WHERE EmployeeName LIKE 'A%';
```

---

### Section 2 — Joins and Subqueries

**Exercise 6. Display employee names with department names.**
```sql
SELECT E.EmployeeName, D.DepartmentName
FROM Employees E
INNER JOIN Departments D ON E.DepartmentId = D.DepartmentId;
```

**Exercise 7. Find departments having no employees.**
```sql
SELECT D.DepartmentId, D.DepartmentName
FROM Departments D
LEFT JOIN Employees E ON D.DepartmentId = E.DepartmentId
WHERE E.EmployeeId IS NULL;
```
*Expected result: `Marketing`.*

**Exercise 8. Find the highest-paid employee in each department.**
```sql
WITH EmployeeRank AS (
    SELECT EmployeeId, EmployeeName, DepartmentId, Salary,
           DENSE_RANK() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS SalaryRank
    FROM Employees
)
SELECT EmployeeName, DepartmentId, Salary
FROM EmployeeRank
WHERE SalaryRank = 1;
```
*Note: `DENSE_RANK()` returns all employees tied for the highest salary.*

**Exercise 9. Find employees earning more than their department's average salary.**
```sql
SELECT E.EmployeeName, E.DepartmentId, E.Salary
FROM Employees E
WHERE E.Salary > (
    SELECT AVG(E2.Salary)
    FROM Employees E2
    WHERE E2.DepartmentId = E.DepartmentId
);
```

**Exercise 10. Display employees with their manager names (Self-Join).**
```sql
SELECT E.EmployeeName AS Employee, M.EmployeeName AS Manager
FROM Employees E
LEFT JOIN Employees M ON E.ManagerId = M.EmployeeId;
```

---

### Section 3 — Window Functions

**Exercise 11. Assign a unique row number to employees ordered by salary.**
```sql
SELECT EmployeeName, Salary,
       ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNumber
FROM Employees;
```

**Exercise 12. Compare `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()`.**
```sql
SELECT EmployeeName, Salary,
       ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNum,
       RANK() OVER (ORDER BY Salary DESC) AS SalaryRank,
       DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Employees;
```
*Key differences:*
- **`ROW_NUMBER()`**: Gives each row a unique number; no rank gaps.
- **`RANK()`**: Same rank for ties; leaves rank gaps.
- **`DENSE_RANK()`**: Same rank for ties; no rank gaps.

**Exercise 13. Calculate a running total of salaries.**
```sql
SELECT EmployeeName, Salary,
       SUM(Salary) OVER (
           ORDER BY EmployeeId
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS RunningTotal
FROM Employees;
```

**Exercise 14. Find the previous employee's salary.**
```sql
SELECT EmployeeName, Salary,
       LAG(Salary) OVER (ORDER BY EmployeeId) AS PreviousSalary
FROM Employees;
```

**Exercise 15. Find the difference between each employee's salary and the next employee's salary.**
```sql
SELECT EmployeeName, Salary,
       LEAD(Salary) OVER (ORDER BY EmployeeId) AS NextSalary,
       LEAD(Salary) OVER (ORDER BY EmployeeId) - Salary AS SalaryDifference
FROM Employees;
```

---

### Section 4 — Advanced SQL Server

**Exercise 16. Delete duplicate records while keeping the lowest `EmployeeId`.**
```sql
WITH DuplicateRecords AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY EmployeeName, Salary ORDER BY EmployeeId) AS RowNum
    FROM Employees
)
DELETE FROM DuplicateRecords
WHERE RowNum > 1;
```
*Tip: Always test the CTE using `SELECT` before running `DELETE` in production.*

**Exercise 17. Find the top two highest-paid employees in each department.**
```sql
WITH RankedEmployees AS (
    SELECT EmployeeName, DepartmentId, Salary,
           ROW_NUMBER() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC, EmployeeId) AS RowNum
    FROM Employees
)
SELECT *
FROM RankedEmployees
WHERE RowNum <= 2;
```
*Note: Use `DENSE_RANK()` instead of `ROW_NUMBER()` if you want to include ties at the second position.*

**Exercise 18. Find departments with an average salary greater than `70000`.**
```sql
SELECT DepartmentId, AVG(Salary) AS AverageSalary
FROM Employees
GROUP BY DepartmentId
HAVING AVG(Salary) > 70000;
```

**Exercise 19. Create a stored procedure to get employees by department.**
```sql
CREATE PROCEDURE GetEmployeesByDepartment
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT EmployeeId, EmployeeName, Salary
    FROM Employees
    WHERE DepartmentId = @DepartmentId;
END;

-- Execution:
EXEC GetEmployeesByDepartment @DepartmentId = 1;
```

**Exercise 20. Implement pagination using `OFFSET` and `FETCH`.**
```sql
DECLARE @PageNumber INT = 2;
DECLARE @PageSize INT = 5;

SELECT EmployeeId, EmployeeName, Salary
FROM Employees
ORDER BY EmployeeId
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;
```
---

### Section 5 — Performance Tuning Interview Questions

These concepts are essential for senior SQL Server interviews and large-scale query optimization:

| # | Question | Key Answer |
| :---: | :--- | :--- |
| **1** | **What is an index?** | A structure that helps SQL Server locate rows efficiently. |
| **2** | **Clustered vs. nonclustered index?** | Clustered defines the table's physical row organization; nonclustered stores a separate index structure with row locators. |
| **3** | **What is an index seek?** | Efficiently navigates an index B-tree to locate specific qualifying rows. |
| **4** | **What is an index scan?** | Reads index pages across a range or the entire index (a scan isn't automatically bad for large result sets). |
| **5** | **What is a key lookup?** | SQL Server retrieves additional non-covered columns from the clustered index after using a nonclustered index. |
| **6** | **What is parameter sniffing?** | SQL Server compiles an execution plan optimized for the parameter values passed during initial compilation. |
| **7** | **What is a deadlock?** | Two or more transactions wait on resources held by each other, creating an unresolvable cycle. |
| **8** | **What is blocking?** | One session waits for another session to release a lock on a shared resource. |
| **9** | **What is SARGability?** | Writing search predicates (`WHERE` clauses) so SQL Server can use indexes efficiently instead of scanning. |
| **10** | **What is Query Store?** | A built-in feature that tracks query performance, execution plans, and runtime statistics over time. |

#### Practical Performance Tuning Exercise

Suppose you have a table with **50 million records**:

```sql
CREATE TABLE Orders (
    OrderId     BIGINT PRIMARY KEY,
    CustomerId  INT,
    OrderDate   DATETIME2,
    OrderStatus VARCHAR(30),
    TotalAmount DECIMAL(18, 2)
);
```

**❌ Slow Query (Non-SARGable):**
Applying `YEAR()` to `OrderDate` prevents SQL Server from using an index seek, forcing a full scan:
```sql
SELECT *
FROM Orders
WHERE YEAR(OrderDate) = 2026;
```

**✅ Improved Query (SARGable Range Filter + Explicit Columns):**
Using a half-open date range (`>=` and `<`) enables an efficient **Index Seek** and avoids `SELECT *`:
```sql
SELECT
    OrderId,
    CustomerId,
    OrderDate,
    OrderStatus,
    TotalAmount
FROM Orders
WHERE OrderDate >= '20260101'
  AND OrderDate < '20270101';
```

**⚡ Supporting Covering Index:**
Including the remaining `SELECT` columns eliminates expensive **Key Lookups** back to the clustered index:
```sql
CREATE NONCLUSTERED INDEX IX_Orders_OrderDate
ON Orders (OrderDate)
INCLUDE (
    CustomerId,
    OrderStatus,
    TotalAmount
);
```

---

### Section 6 — Recursive CTEs, `CROSS APPLY`, and Gaps & Islands

**Exercise 21. Build a full organizational hierarchy path using a Recursive CTE.**
```sql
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
```

**Exercise 22. Fetch the top 3 most recent orders per VIP customer using `CROSS APPLY`.**
```sql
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
```

**Exercise 23. Gaps and Islands — Find consecutive order days per customer.**
```sql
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
```

---

### Section 7 — Production Batching, Upserts & Safe Transactions

**Exercise 24. Chunked batch delete to prevent lock escalation and transaction log bloat.**
```sql
SET NOCOUNT ON;

DECLARE @BatchSize INT = 4000;
DECLARE @RowsAffected INT = 1;
DECLARE @CutoffDate DATETIME2(0) = DATEADD(YEAR, -2, GETDATE());

WHILE @RowsAffected > 0
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE TOP (@BatchSize)
        FROM dbo.SalesOrders
        WHERE OrderStatus = 'Cancelled'
          AND OrderDate < @CutoffDate;

        SET @RowsAffected = @@ROWCOUNT;

        COMMIT TRANSACTION;

        IF @RowsAffected > 0
            WAITFOR DELAY '00:00:00.050';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
```
*Senior Tip: Keeping batches at `4,000` rows avoids SQL Server's `~5,000`-lock escalation threshold so concurrent OLTP reads and writes aren't blocked by an exclusive table lock.*

**Exercise 25. Production-grade stored procedure with `XACT_ABORT` and `TRY...CATCH`.**
```sql
CREATE OR ALTER PROCEDURE dbo.usp_TransferEmployeeDepartment
    @EmployeeId      INT,
    @NewDepartmentId INT,
    @NewSalary       DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Departments WHERE DepartmentId = @NewDepartmentId)
            THROW 50001, 'Target DepartmentId does not exist.', 1;

        UPDATE dbo.Employees
        SET DepartmentId = @NewDepartmentId,
            Salary       = @NewSalary
        WHERE EmployeeId = @EmployeeId;

        IF @@ROWCOUNT = 0
            THROW 50002, 'EmployeeId not found.', 1;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
```

---

### Section 8 — Execution Plan Diagnostics & Parameter Sniffing

**Exercise 26. Diagnose and fix implicit conversions (`VARCHAR` vs. `NVARCHAR`).**
```sql
-- ❌ Slow: Passing NVARCHAR (N'...') to a VARCHAR column forces a full scan
SELECT OrderID, CustomerID, TotalAmount
FROM dbo.SalesOrders
WHERE OrderNumber = N'ORD-0000500';

-- ✅ Fast: Matching the exact VARCHAR data type enables an Index Seek
SELECT OrderID, CustomerID, TotalAmount
FROM dbo.SalesOrders
WHERE OrderNumber = 'ORD-0000500';
```

**Exercise 27. Parameter sniffing remediation for skewed data distributions.**
```sql
CREATE OR ALTER PROCEDURE dbo.usp_GetOrdersByStatus
    @OrderStatus VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        OrderID,
        CustomerID,
        OrderDate,
        TotalAmount
    FROM dbo.SalesOrders
    WHERE OrderStatus = @OrderStatus
    OPTION (RECOMPILE);
END;
```

---

### Section 9 — Concurrency, Isolation Levels & Deadlock Prevention

**Exercise 28. Atomic upsert without race conditions (`UPDLOCK` + `HOLDLOCK`).**
```sql
CREATE OR ALTER PROCEDURE dbo.usp_UpsertDepartmentBudget
    @DepartmentName NVARCHAR(50),
    @Location       NVARCHAR(50),
    @Budget         DECIMAL(14, 2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    UPDATE dbo.Departments WITH (UPDLOCK, HOLDLOCK)
    SET Location = @Location,
        Budget   = @Budget
    WHERE DepartmentName = @DepartmentName;

    IF @@ROWCOUNT = 0
    BEGIN
        INSERT INTO dbo.Departments (DepartmentName, Location, Budget)
        VALUES (@DepartmentName, @Location, @Budget);
    END

    COMMIT TRANSACTION;
END;
```

**Exercise 29. Inspect row versioning (RCSI) and diagnose live blocking chains.**
```sql
-- Check Read Committed Snapshot Isolation (RCSI) status
SELECT
    name,
    is_read_committed_snapshot_on,
    snapshot_isolation_state_desc
FROM sys.databases
WHERE name = N'PracticeSalesDB';

-- Identify live blocking sessions and offending SQL text
SELECT
    r.session_id AS BlockedSessionId,
    r.blocking_session_id AS BlockingSessionId,
    r.wait_type,
    r.wait_time / 1000.0 AS WaitSeconds,
    t.text AS BlockedQueryText
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id <> 0;
```

---

### Section 10 — Advanced Indexing Architecture at Scale

**Exercise 30. Filtered Index for active/pending workflow queues.**
```sql
CREATE NONCLUSTERED INDEX IX_SalesOrders_PendingOnly
ON dbo.SalesOrders (OrderDate, CustomerID)
INCLUDE (OrderNumber, TotalAmount)
WHERE OrderStatus = 'Pending';

SELECT OrderNumber, CustomerID, OrderDate, TotalAmount
FROM dbo.SalesOrders
WHERE OrderStatus = 'Pending'
  AND OrderDate >= DATEADD(DAY, -30, GETDATE());
```

**Exercise 31. Nonclustered Columnstore Index (NCCI) for real-time HTAP analytics.**
```sql
CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_SalesOrders_Analytics
ON dbo.SalesOrders (
    OrderDate,
    CustomerID,
    ProductID,
    Quantity,
    TotalAmount,
    OrderStatus
);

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
```
