-- ============================================================================
-- SECTION 8 — EXECUTION PLAN DIAGNOSTICS & PARAMETER SNIFFING (Day8.sql)
-- ============================================================================
USE PracticeSalesDB;
GO

SET STATISTICS IO, TIME ON;
GO

-- ============================================================================
-- Exercise 26: Diagnose & Fix Implicit Conversion (Data Type Precedence)
-- ============================================================================
-- BAD: Passing NVARCHAR (N'ORD-0000500') to a VARCHAR(25) column forces scan
SELECT OrderID, CustomerID, TotalAmount
FROM dbo.SalesOrders
WHERE OrderNumber = N'ORD-0000500';

-- GOOD: Match exact VARCHAR type to enable Index Seek
SELECT OrderID, CustomerID, TotalAmount
FROM dbo.SalesOrders
WHERE OrderNumber = 'ORD-0000500';

-- ============================================================================
-- Exercise 27: Parameter Sniffing Demonstration & Remediation
-- ============================================================================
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
GO

EXEC dbo.usp_GetOrdersByStatus @OrderStatus = 'Pending';
GO

SET STATISTICS IO, TIME OFF;
GO
