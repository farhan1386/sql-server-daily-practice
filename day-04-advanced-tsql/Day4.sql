-- ============================================================================
-- SECTION 4 — ADVANCED SQL SERVER
-- ============================================================================

-- ============================================================================
-- Exercise 16: Delete duplicate records while keeping the lowest EmployeeId
-- ============================================================================
-- Tip: Always test the CTE using SELECT before running DELETE in production
WITH DuplicateRecords AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY EmployeeName, Salary ORDER BY EmployeeId) AS RowNum
    FROM
        Employees
)
DELETE FROM
    DuplicateRecords
WHERE
    RowNum > 1;


-- ============================================================================
-- Exercise 17: Find the top two highest-paid employees in each department
-- ============================================================================
-- Note: Use DENSE_RANK() instead of ROW_NUMBER() to include ties at 2nd place
WITH RankedEmployees AS (
    SELECT
        EmployeeName,
        DepartmentId,
        Salary,
        ROW_NUMBER() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC, EmployeeId) AS RowNum
    FROM
        Employees
)
SELECT
    *
FROM
    RankedEmployees
WHERE
    RowNum <= 2;


-- ============================================================================
-- Exercise 18: Find departments with an average salary greater than 70000
-- ============================================================================
SELECT
    DepartmentId,
    AVG(Salary) AS AverageSalary
FROM
    Employees
GROUP BY
    DepartmentId
HAVING
    AVG(Salary) > 70000;


-- ============================================================================
-- Exercise 19: Create a stored procedure to get employees by department
-- ============================================================================
CREATE PROCEDURE GetEmployeesByDepartment
    @DepartmentId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        EmployeeId,
        EmployeeName,
        Salary
    FROM
        Employees
    WHERE
        DepartmentId = @DepartmentId;
END;
GO

-- Execution:
EXEC GetEmployeesByDepartment @DepartmentId = 1;


-- ============================================================================
-- Exercise 20: Implement pagination using OFFSET and FETCH
-- ============================================================================
DECLARE @PageNumber INT = 2;
DECLARE @PageSize INT = 5;

SELECT
    EmployeeId,
    EmployeeName,
    Salary
FROM
    Employees
ORDER BY
    EmployeeId
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;
