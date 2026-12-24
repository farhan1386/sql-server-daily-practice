-- ============================================================================
-- SQL Server Practice Database Extension: Departments & Employees (100,000+ rows)
-- ============================================================================
-- Description: Adds dbo.Departments and dbo.Employees to PracticeSalesDB,
--              tailored specifically for all 20 SQL practice exercises (including
--              empty departments, salary ties, manager hierarchies, and exact
--              EmployeeName + Salary duplicates for Question 16).
-- ============================================================================

USE PracticeSalesDB;
GO

SET NOCOUNT ON;
GO

-- ============================================================================
-- 1. DROP EXISTING HR TABLES IF RE-RUNNING THIS SCRIPT
-- ============================================================================
IF OBJECT_ID('dbo.Employees', 'U') IS NOT NULL
    DROP TABLE dbo.Employees;

IF OBJECT_ID('dbo.Departments', 'U') IS NOT NULL
    DROP TABLE dbo.Departments;
GO

-- ============================================================================
-- 2. CREATE DEPARTMENTS & EMPLOYEES TABLES
-- ============================================================================
CREATE TABLE dbo.Departments (
    DepartmentId    INT IDENTITY(1,1) NOT NULL,
    DepartmentName  NVARCHAR(50) NOT NULL,
    Location        NVARCHAR(50) NOT NULL,
    Budget          DECIMAL(14, 2) NOT NULL,
    CONSTRAINT PK_Departments PRIMARY KEY CLUSTERED (DepartmentId)
);

CREATE TABLE dbo.Employees (
    EmployeeId      INT IDENTITY(1,1) NOT NULL,
    EmployeeName    NVARCHAR(100) NOT NULL,
    Email           NVARCHAR(120) NULL,
    DepartmentId    INT NULL,
    ManagerId       INT NULL,
    Salary          DECIMAL(10, 2) NOT NULL,
    HireDate        DATE NOT NULL,
    JobTitle        NVARCHAR(60) NOT NULL,
    CONSTRAINT PK_Employees PRIMARY KEY CLUSTERED (EmployeeId),
    CONSTRAINT FK_Employees_Departments FOREIGN KEY (DepartmentId) REFERENCES dbo.Departments(DepartmentId),
    CONSTRAINT FK_Employees_Manager FOREIGN KEY (ManagerId) REFERENCES dbo.Employees(EmployeeId)
);
GO

-- ============================================================================
-- 3. POPULATE DEPARTMENTS (10 ROWS, INCLUDING EMPTY DEPARTMENTS FOR Q7)
-- ============================================================================
PRINT 'Populating Departments (10 rows)...';

INSERT INTO dbo.Departments (DepartmentName, Location, Budget)
VALUES
    ('Engineering',          'Bengaluru', 15000000.00), -- Dept 1
    ('Data & Analytics',     'Hyderabad',  8500000.00), -- Dept 2
    ('Sales & Partnerships', 'Mumbai',    12000000.00), -- Dept 3
    ('Human Resources',      'Jaipur',     3500000.00), -- Dept 4
    ('Finance & Legal',      'Delhi',      6000000.00), -- Dept 5
    ('Customer Success',     'Pune',       5000000.00), -- Dept 6
    ('Product Management',   'Bengaluru',  7500000.00), -- Dept 7
    ('IT Infrastructure',    'Chennai',    4500000.00), -- Dept 8
    ('R&D Innovation Lab',   'Bengaluru',  4000000.00), -- Dept 9  (Intentionally Empty for Q7)
    ('Mergers & Strategy',   'Mumbai',     9000000.00); -- Dept 10 (Intentionally Empty for Q7)
GO

-- ============================================================================
-- 4. POPULATE LEADERSHIP / MANAGERS (ROWS 1 TO 20)
-- ============================================================================
PRINT 'Populating Leadership & Managers (20 rows)...';

-- Top Executive (EmployeeId = 1, ManagerId = NULL)
INSERT INTO dbo.Employees (EmployeeName, Email, DepartmentId, ManagerId, Salary, HireDate, JobTitle)
VALUES ('Aarav Singhania', 'aarav.singhania@company.com', 1, NULL, 250000.00, '2018-01-15', 'Chief Executive Officer');

-- Department Heads & Senior Managers (EmployeeIds 2 to 20)
-- Includes intentional salary ties in departments for Question 8 & Question 12
INSERT INTO dbo.Employees (EmployeeName, Email, DepartmentId, ManagerId, Salary, HireDate, JobTitle)
VALUES
    ('Ananya Sharma',     'ananya.sharma@company.com',     1, 1, 185000.00, '2018-04-10', 'VP of Engineering'),
    ('Vikramaditya Rao',  'vikram.rao@company.com',        1, 1, 185000.00, '2018-06-01', 'Principal Architect'),       -- Tie for highest in Dept 1
    ('Rohan Mehta',       'rohan.mehta@company.com',       2, 1, 165000.00, '2019-02-12', 'Director of Data'),
    ('Priya Nair',        'priya.nair@company.com',        3, 1, 160000.00, '2019-03-18', 'VP of Sales'),
    ('Kabir Malhotra',    'kabir.malhotra@company.com',    3, 1, 160000.00, '2019-05-22', 'Enterprise Sales Head'),     -- Tie for highest in Dept 3
    ('Meera Joshi',       'meera.joshi@company.com',       4, 1, 115000.00, '2019-07-08', 'HR Director'),
    ('Siddharth Verma',   'siddharth.verma@company.com',   5, 1, 150000.00, '2019-09-14', 'Finance Controller'),
    ('Neha Kapoor',       'neha.kapoor@company.com',       6, 1, 125000.00, '2020-01-10', 'Head of Customer Success'),
    ('Arjun Rathore',     'arjun.rathore@company.com',     7, 1, 170000.00, '2020-02-19', 'VP of Product'),
    ('Divya Menon',       'divya.menon@company.com',       8, 1, 135000.00, '2020-04-05', 'IT Operations Director'),
    ('Aditya Kulkarni',   'aditya.kulkarni@company.com',   1, 2, 140000.00, '2020-06-15', 'Engineering Manager'),
    ('Kavya Iyer',        'kavya.iyer@company.com',        1, 2, 140000.00, '2020-08-20', 'Engineering Manager'),
    ('Devansh Patel',     'devansh.patel@company.com',     2, 4, 130000.00, '2020-11-01', 'Data Engineering Manager'),
    ('Sneha Reddy',       'sneha.reddy@company.com',       3, 5, 120000.00, '2021-01-12', 'Regional Sales Manager'),
    ('Manish Tiwari',     'manish.tiwari@company.com',     4, 7,  85000.00, '2021-03-03', 'Talent Acquisition Lead'),
    ('Pooja Bansal',      'pooja.bansal@company.com',      5, 8, 110000.00, '2021-05-17', 'Senior Legal Counsel'),
    ('Karan Gill',        'karan.gill@company.com',        6, 9,  95000.00, '2021-07-25', 'Support Operations Lead'),
    ('Nandini Deshmukh',  'nandini.deshmukh@company.com',  7, 10,132000.00, '2021-09-09', 'Group Product Manager'),
    ('Harshvardhan Jain', 'harsh.jain@company.com',        8, 11,105000.00, '2021-11-30', 'Cloud Security Lead');
GO

-- ============================================================================
-- 5. POPULATE 100,000 STAFF EMPLOYEES (HIGH-SPEED SET-BASED TALLY CTE)
-- ============================================================================
-- Note: Departments 1, 2, 3, 5, 7 have higher salary bands (avg > 70,000)
--       Departments 4, 6, 8 have lower salary bands (avg < 70,000) for Q18.
--       Departments 9 & 10 are excluded here so they remain empty for Q7.
-- ============================================================================
PRINT 'Populating 100,000 Staff Employees...';

;WITH
  E1(N) AS (SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL
            SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1 UNION ALL SELECT 1),
  E2(N) AS (SELECT 1 FROM E1 a CROSS JOIN E1 b), -- 100
  E4(N) AS (SELECT 1 FROM E2 a CROSS JOIN E2 b), -- 10,000
  E5(N) AS (SELECT 1 FROM E4 a CROSS JOIN E1 b), -- 100,000
  Tally(N) AS (
      SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM E5
  ),
  Seeds AS (
      SELECT
          N,
          ABS(CHECKSUM(NEWID())) AS R1,
          ABS(CHECKSUM(NEWID())) AS R2,
          ABS(CHECKSUM(NEWID())) AS R3,
          (N % 8) + 1 AS DeptId -- Assigns to Departments 1 through 8 only
      FROM Tally
  )
INSERT INTO dbo.Employees WITH (TABLOCK) (
    EmployeeName,
    Email,
    DepartmentId,
    ManagerId,
    Salary,
    HireDate,
    JobTitle
)
SELECT
    -- Mix of names starting with 'A' and other letters for Question 5
    CASE (R1 % 16)
        WHEN 0  THEN 'Aarav'
        WHEN 1  THEN 'Ananya'
        WHEN 2  THEN 'Aditya'
        WHEN 3  THEN 'Arjun'
        WHEN 4  THEN 'Aditi'
        WHEN 5  THEN 'Akash'
        WHEN 6  THEN 'Rohan'
        WHEN 7  THEN 'Priya'
        WHEN 8  THEN 'Vikram'
        WHEN 9  THEN 'Kavya'
        WHEN 10 THEN 'Siddharth'
        WHEN 11 THEN 'Neha'
        WHEN 12 THEN 'Devansh'
        WHEN 13 THEN 'Meera'
        WHEN 14 THEN 'Karan'
        ELSE 'Sneha'
    END + ' ' +
    CASE ((R1 / 16) % 15)
        WHEN 0  THEN 'Sharma'
        WHEN 1  THEN 'Verma'
        WHEN 2  THEN 'Patel'
        WHEN 3  THEN 'Mehta'
        WHEN 4  THEN 'Rathore'
        WHEN 5  THEN 'Singh'
        WHEN 6  THEN 'Gupta'
        WHEN 7  THEN 'Joshi'
        WHEN 8  THEN 'Nair'
        WHEN 9  THEN 'Reddy'
        WHEN 10 THEN 'Kulkarni'
        WHEN 11 THEN 'Iyer'
        WHEN 12 THEN 'Kapoor'
        WHEN 13 THEN 'Malhotra'
        ELSE 'Jain'
    END AS EmployeeName,
    'emp' + CAST(N + 20 AS VARCHAR(10)) + '@company.com' AS Email,
    DeptId AS DepartmentId,
    -- Map realistic ManagerId based on DepartmentId
    CASE DeptId
        WHEN 1 THEN CASE WHEN R2 % 2 = 0 THEN 12 ELSE 13 END
        WHEN 2 THEN 14
        WHEN 3 THEN 15
        WHEN 4 THEN 16
        WHEN 5 THEN 17
        WHEN 6 THEN 18
        WHEN 7 THEN 19
        WHEN 8 THEN 20
    END AS ManagerId,
    -- Salary bands designed so some departments average > 70,000 and others < 70,000 (for Q18)
    -- Also produces clean round numbers so duplicates & ties occur naturally (for Q4 & Q12)
    CASE DeptId
        WHEN 1 THEN 75000.00 + ((R3 % 12) * 5000.00) -- 75k to 130k (Avg ~102.5k)
        WHEN 2 THEN 70000.00 + ((R3 % 11) * 5000.00) -- 70k to 120k (Avg ~95k)
        WHEN 3 THEN 60000.00 + ((R3 % 12) * 5000.00) -- 60k to 115k (Avg ~87.5k)
        WHEN 4 THEN 35000.00 + ((R3 % 8)  * 4000.00) -- 35k to 63k  (Avg ~49k)
        WHEN 5 THEN 65000.00 + ((R3 % 10) * 5000.00) -- 65k to 110k (Avg ~87.5k)
        WHEN 6 THEN 32000.00 + ((R3 % 9)  * 4000.00) -- 32k to 64k  (Avg ~48k)
        WHEN 7 THEN 72000.00 + ((R3 % 11) * 5000.00) -- 72k to 122k (Avg ~97k)
        WHEN 8 THEN 40000.00 + ((R3 % 9)  * 4000.00) -- 40k to 72k  (Avg ~56k)
    END AS Salary,
    DATEADD(DAY, -(R2 % 1800), CAST(GETDATE() AS DATE)) AS HireDate,
    CASE DeptId
        WHEN 1 THEN 'Software Engineer'
        WHEN 2 THEN 'Data Analyst'
        WHEN 3 THEN 'Account Executive'
        WHEN 4 THEN 'HR Specialist'
        WHEN 5 THEN 'Financial Analyst'
        WHEN 6 THEN 'Customer Support Specialist'
        WHEN 7 THEN 'Product Analyst'
        WHEN 8 THEN 'Systems Administrator'
    END AS JobTitle
FROM Seeds;
GO

-- ============================================================================
-- 6. INSERT INTENTIONAL EXACT DUPLICATES FOR QUESTION 16
-- ============================================================================
-- Question 16 asks to delete duplicate records while keeping one record for
-- each EmployeeName and Salary combination (keeping the lowest EmployeeId).
PRINT 'Inserting intentional exact (EmployeeName, Salary) duplicate rows for Question 16...';

INSERT INTO dbo.Employees (EmployeeName, Email, DepartmentId, ManagerId, Salary, HireDate, JobTitle)
VALUES
    ('Amitabh Verma',  'amitabh.v1@company.com', 1, 12, 92500.00, '2023-01-10', 'Software Engineer'),
    ('Amitabh Verma',  'amitabh.v2@company.com', 1, 12, 92500.00, '2023-01-10', 'Software Engineer'),
    ('Amitabh Verma',  'amitabh.v3@company.com', 1, 12, 92500.00, '2023-01-10', 'Software Engineer'),
    ('Anushka Sen',    'anushka.s1@company.com', 2, 14, 88500.00, '2023-04-15', 'Data Analyst'),
    ('Anushka Sen',    'anushka.s2@company.com', 2, 14, 88500.00, '2023-04-15', 'Data Analyst'),
    ('Rajesh Khanna',  'rajesh.k1@company.com',  3, 15, 77500.00, '2023-07-20', 'Account Executive'),
    ('Rajesh Khanna',  'rajesh.k2@company.com',  3, 15, 77500.00, '2023-07-20', 'Account Executive');
GO

-- ============================================================================
-- 7. CREATE INDEXES FOR PERFORMANCE & TUNING
-- ============================================================================
PRINT 'Creating Indexes on dbo.Employees...';

CREATE NONCLUSTERED INDEX IX_Employees_DepartmentId
ON dbo.Employees (DepartmentId)
INCLUDE (EmployeeName, Salary);

CREATE NONCLUSTERED INDEX IX_Employees_Salary
ON dbo.Employees (Salary DESC)
INCLUDE (EmployeeName, DepartmentId);

CREATE NONCLUSTERED INDEX IX_Employees_ManagerId
ON dbo.Employees (ManagerId);
GO

-- ============================================================================
-- 8. VERIFY SETUP
-- ============================================================================
SELECT 'Departments' AS TableName, COUNT(*) AS [RowCount] FROM dbo.Departments
UNION ALL
SELECT 'Employees'   AS TableName, COUNT(*) AS [RowCount] FROM dbo.Employees;

-- Preview Department Breakdown (Verify empty departments for Q7 & Avg Salary > 70k for Q18)
SELECT
    d.DepartmentId,
    d.DepartmentName,
    COUNT(e.EmployeeId) AS EmployeeCount,
    CAST(ISNULL(AVG(e.Salary), 0) AS DECIMAL(10, 2)) AS AvgSalary,
    MAX(e.Salary) AS MaxSalary
FROM dbo.Departments d
LEFT JOIN dbo.Employees e ON d.DepartmentId = e.DepartmentId
GROUP BY d.DepartmentId, d.DepartmentName
ORDER BY d.DepartmentId;
GO
