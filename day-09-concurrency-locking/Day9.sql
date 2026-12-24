-- ============================================================================
-- SECTION 9 — CONCURRENCY, ISOLATION LEVELS & DEADLOCK PREVENTION (Day9.sql)
-- ============================================================================
USE PracticeSalesDB;
GO

-- ============================================================================
-- Exercise 28: Atomic Upsert without Race Conditions (UPDLOCK + HOLDLOCK)
-- ============================================================================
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
GO

-- ============================================================================
-- Exercise 29: Check Active Blocking & Row Versioning (RCSI) Status
-- ============================================================================
SELECT
    name,
    is_read_committed_snapshot_on,
    snapshot_isolation_state_desc
FROM sys.databases
WHERE name = N'PracticeSalesDB';

SELECT
    r.session_id AS BlockedSessionId,
    r.blocking_session_id AS BlockingSessionId,
    r.wait_type,
    r.wait_time / 1000.0 AS WaitSeconds,
    t.text AS BlockedQueryText
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id <> 0;
GO
