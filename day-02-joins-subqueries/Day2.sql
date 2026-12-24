-- ============================================================================
-- SECTION 2 — JOINS AND SUBQUERIES
-- ============================================================================

-- ============================================================================
-- Exercise 6: Display employee names with department names
-- ============================================================================
SELECT
    E.EmployeeName,
    D.DepartmentName
FROM
    Employees E
INNER JOIN
    Departments D ON E.DepartmentId = D.DepartmentId;


-- ============================================================================
-- Exercise 7: Find departments having no employees
-- ============================================================================
-- Expected result: Marketing
SELECT
    D.DepartmentId,
    D.DepartmentName
FROM
    Departments D
LEFT JOIN
    Employees E ON D.DepartmentId = E.DepartmentId
WHERE
    E.EmployeeId IS NULL;


-- ============================================================================
-- Exercise 8: Find the highest-paid employee in each department
-- ============================================================================
-- Note: DENSE_RANK() returns all employees tied for the highest salary
WITH EmployeeRank AS (
    SELECT
        EmployeeId,
        EmployeeName,
        DepartmentId,
        Salary,
        DENSE_RANK() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS SalaryRank
    FROM
        Employees
)
SELECT
    EmployeeName,
    DepartmentId,
    Salary
FROM
    EmployeeRank
WHERE
    SalaryRank = 1;


-- ============================================================================
-- Exercise 9: Find employees earning more than their department's average salary
-- ============================================================================
SELECT
    E.EmployeeName,
    E.DepartmentId,
    E.Salary
FROM
    Employees E
WHERE
    E.Salary > (
        SELECT
            AVG(E2.Salary)
        FROM
            Employees E2
        WHERE
            E2.DepartmentId = E.DepartmentId
    );


-- ============================================================================
-- Exercise 10: Display employees with their manager names (Self-Join)
-- ============================================================================
SELECT
    E.EmployeeName AS Employee,
    M.EmployeeName AS Manager
FROM
    Employees E
LEFT JOIN
    Employees M ON E.ManagerId = M.EmployeeId;
