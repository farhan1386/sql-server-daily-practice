-- ============================================================================
-- SECTION 3 — WINDOW FUNCTIONS
-- ============================================================================

-- ============================================================================
-- Exercise 11: Assign a unique row number to employees ordered by salary
-- ============================================================================
SELECT
    EmployeeName,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNumber
FROM
    Employees;


-- ============================================================================
-- Exercise 12: Compare ROW_NUMBER(), RANK(), and DENSE_RANK()
-- ============================================================================
-- Key differences:
--   ROW_NUMBER() : Gives each row a unique number; no rank gaps.
--   RANK()       : Same rank for ties; leaves rank gaps.
--   DENSE_RANK() : Same rank for ties; no rank gaps.
SELECT
    EmployeeName,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNum,
    RANK() OVER (ORDER BY Salary DESC) AS SalaryRank,
    DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM
    Employees;


-- ============================================================================
-- Exercise 13: Calculate a running total of salaries
-- ============================================================================
SELECT
    EmployeeName,
    Salary,
    SUM(Salary) OVER (
        ORDER BY EmployeeId
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningTotal
FROM
    Employees;


-- ============================================================================
-- Exercise 14: Find the previous employee's salary
-- ============================================================================
SELECT
    EmployeeName,
    Salary,
    LAG(Salary) OVER (ORDER BY EmployeeId) AS PreviousSalary
FROM
    Employees;


-- ============================================================================
-- Exercise 15: Find the difference between each employee's salary and the next
-- ============================================================================
SELECT
    EmployeeName,
    Salary,
    LEAD(Salary) OVER (ORDER BY EmployeeId) AS NextSalary,
    LEAD(Salary) OVER (ORDER BY EmployeeId) - Salary AS SalaryDifference
FROM
    Employees;
