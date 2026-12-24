-- ============================================================================
-- 1. Find the highest salary
-- ============================================================================
SELECT
    MAX(Salary) AS HighestSalary
FROM
    Employees;


-- ============================================================================
-- 2. Find the second-highest distinct salary
-- ============================================================================
SELECT
    MAX(Salary) AS SecondHighestSalary
FROM
    Employees
WHERE
    Salary < (SELECT MAX(Salary) FROM Employees);


-- ============================================================================
-- Exercise 2: Find the third-highest distinct salary
-- ============================================================================
SELECT DISTINCT
    Salary AS ThirdHighestSalary
FROM (
    SELECT
        Salary,
        DENSE_RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
    FROM
        Employees
) RankedSalaries
WHERE
    SalaryRank = 3;


-- ============================================================================
-- Exercise 3: Find employees earning more than the average salary
-- ============================================================================
SELECT
    EmployeeId,
    EmployeeName,
    Salary
FROM
    Employees
WHERE
    Salary > (SELECT AVG(Salary) FROM Employees);


-- ============================================================================
-- Exercise 4: Find duplicate salaries
-- ============================================================================
SELECT
    Salary,
    COUNT(*) AS EmployeeCount
FROM
    Employees
GROUP BY
    Salary
HAVING
    COUNT(*) > 1;


-- ============================================================================
-- Exercise 5: Find employees whose names start with 'A'
-- ============================================================================
SELECT
    *
FROM
    Employees
WHERE
    EmployeeName LIKE 'A%';
