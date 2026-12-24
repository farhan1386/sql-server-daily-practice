-- ============================================================================
-- SECTION 5 — PERFORMANCE TUNING INTERVIEW QUESTIONS & PRACTICAL EXERCISE
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Key Interview Concepts Summary
-- ----------------------------------------------------------------------------
--  1. Index                 : A B-tree/columnstore structure that helps SQL Server locate rows efficiently.
--  2. Clustered vs. Non-    : Clustered defines physical row order (1 per table); nonclustered stores a
--     Clustered Index         separate structure with row locators pointing back to the data.
--  3. Index Seek            : Navigates an index B-tree directly to locate specific qualifying rows.
--  4. Index Scan            : Reads index pages across a range or entire index (ideal for large scans).
--  5. Key Lookup            : Retrieves non-covered columns from the clustered index via row locator.
--  6. Parameter Sniffing    : Compiles a plan optimized for the parameter values passed on first run.
--  7. Deadlock              : Two+ sessions wait on locks held by each other in an unresolvable cycle.
--  8. Blocking              : One session waits for another session to release a lock on a resource.
--  9. SARGability           : Writing predicates so SQL Server can use index seeks instead of scans.
-- 10. Query Store           : Built-in feature tracking execution plans and runtime stats over time.


-- ============================================================================
-- Practical Performance Tuning Exercise (50 Million Records)
-- ============================================================================

-- 1. Base Table Schema
CREATE TABLE Orders (
    OrderId     BIGINT PRIMARY KEY,
    CustomerId  INT,
    OrderDate   DATETIME2,
    OrderStatus VARCHAR(30),
    TotalAmount DECIMAL(18, 2)
);
GO


-- 2. Slow Query (Non-SARGable)
-- Issue: Wrapping OrderDate in YEAR() prevents an Index Seek, forcing a full scan.
SELECT
    *
FROM
    Orders
WHERE
    YEAR(OrderDate) = 2026;


-- 3. Improved Query (SARGable Range Filter + Explicit Columns)
-- Fix: Half-open date range (>= and <) enables an Index Seek and avoids SELECT *.
SELECT
    OrderId,
    CustomerId,
    OrderDate,
    OrderStatus,
    TotalAmount
FROM
    Orders
WHERE
    OrderDate >= '20260101'
    AND OrderDate < '20270101';


-- 4. Supporting Covering Index
-- Fix: INCLUDE eliminates expensive Key Lookups back to the clustered index.
-- Note: OrderId is already included automatically as the clustered primary key.
CREATE NONCLUSTERED INDEX IX_Orders_OrderDate
ON Orders (OrderDate)
INCLUDE (
    CustomerId,
    OrderStatus,
    TotalAmount
);
GO
