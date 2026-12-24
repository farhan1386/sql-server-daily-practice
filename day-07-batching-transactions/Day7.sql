-- ============================================================================
-- SECTION 7 — PRODUCTION BATCHING, UPSERTS & SAFE TRANSACTIONS (Day7.sql)
-- ============================================================================
USE PracticeSalesDB;
GO

-- ============================================================================
-- Exercise 24: Chunked Batch Delete to prevent Lock Escalation & Log Bloat
-- ============================================================================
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
GO

-- ============================================================================
-- Exercise 25: Production-Grade Stored Procedure with XACT_ABORT & TRY...CATCH
-- ============================================================================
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
GO
