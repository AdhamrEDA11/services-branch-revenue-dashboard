/* =====================================================================================
   ServicesBranch - schema reconstruction
   -------------------------------------------------------------------------------------
   This is NOT the script that created the database. The original was not part of the
   project material and does not exist in the Drive folder. This file rebuilds the two
   tables, the keys, the foreign key and the date table in the shape the Power BI model
   view and the SQL Server diagram show, so that the model in this repository can be
   read as SQL rather than only as screenshots.

   What is taken from the artifacts:
     - table names, column names and column order   (model view and SSMS results)
     - the primary keys                             (key icons in the model view)
     - the one foreign key                          (diagram and model relationship)
     - the four Branch_data rows                    (SSMS query results)
     - value ranges and shapes for the types        (SSMS query results)

   What is reconstructed rather than known:
     - data types and lengths, chosen to hold the values that are visible
     - the indexes, which are a reasonable addition rather than something the report shows
     - the date table's contents: its columns are visible, its rows are not, so the table
       is created empty. Populate it before the report can read a date.

   The service rows are not seeded. Ten of them are visible in the screenshots, but the
   table holds far more than ten, and seeding ten would make a partial table look like a
   whole one.
   ===================================================================================== */

IF DB_ID('ServicesBranch') IS NULL
    CREATE DATABASE ServicesBranch;
GO

USE ServicesBranch;
GO

/* ------------------------------------------------------------------------------------
   Branch_data - one row per branch. Four rows, seeded below because all four are
   visible in the query results.
   ------------------------------------------------------------------------------------ */

IF OBJECT_ID('dbo.Branch_data', 'U') IS NOT NULL DROP TABLE dbo.Branch_data;
GO

CREATE TABLE dbo.Branch_data
(
    Branch_ID   char(2)       NOT NULL CONSTRAINT PK_Branch_data PRIMARY KEY,
    Country     nvarchar(100) NOT NULL,
    Region      nvarchar(50)  NOT NULL
);
GO

INSERT INTO dbo.Branch_data (Branch_ID, Country, Region)
VALUES ('AM', N'United States',  N'Americas'),
       ('AP', N'China',          N'Apac'),
       ('EA', N'Nigeria',        N'Emea'),
       ('EM', N'United Kingdom', N'Europe');
GO

/* ------------------------------------------------------------------------------------
   Services_data - one row per service delivered and billed.
   total_revenue is stored, not computed: in the sample it equals hours * hourly_rate on
   every row, and it is the column the report sums.
   ------------------------------------------------------------------------------------ */

IF OBJECT_ID('dbo.Services_data', 'U') IS NOT NULL DROP TABLE dbo.Services_data;
GO

CREATE TABLE dbo.Services_data
(
    service_id          int            IDENTITY (1, 1) NOT NULL
        CONSTRAINT PK_Services_data PRIMARY KEY,
    service_type_id     int            NOT NULL,
    client_name         nvarchar(200)  NOT NULL,
    hours               int            NOT NULL,
    service_date        date           NOT NULL,
    service_time        time(7)        NOT NULL,
    hourly_rate         decimal(18, 2) NOT NULL,
    total_revenue       decimal(18, 2) NOT NULL,
    branch_id           char(2)        NOT NULL,
    department          nvarchar(50)   NOT NULL,
    service_description nvarchar(200)  NULL,
    CONSTRAINT FK_Services_data_Branch_data
        FOREIGN KEY (branch_id) REFERENCES dbo.Branch_data (Branch_ID)
);
GO

/* The relationship is the one the report relies on; these indexes make the join and the
   date filtering cheap. Neither index is visible in the artifacts. */
CREATE INDEX IX_Services_data_branch_id    ON dbo.Services_data (branch_id);
CREATE INDEX IX_Services_data_service_date ON dbo.Services_data (service_date);
GO

/* ------------------------------------------------------------------------------------
   Table Date - the date table the month and quarter slicers read.
   Columns as the model view shows them. Rows are not visible in any screenshot, so the
   table is left empty; load it before using the report.
   ------------------------------------------------------------------------------------ */

IF OBJECT_ID('dbo.[Table Date]', 'U') IS NOT NULL DROP TABLE dbo.[Table Date];
GO

CREATE TABLE dbo.[Table Date]
(
    [Date]    date         NOT NULL CONSTRAINT PK_Table_Date PRIMARY KEY,
    [Month]   nvarchar(20) NOT NULL,
    [quarter] nvarchar(10) NOT NULL,
    [year]    int          NOT NULL
);
GO

/* ------------------------------------------------------------------------------------
   Checks
   ------------------------------------------------------------------------------------ */

SELECT 'Branch_data' AS [table], COUNT(*) AS [rows] FROM dbo.Branch_data
UNION ALL
SELECT 'Services_data', COUNT(*) FROM dbo.Services_data
UNION ALL
SELECT 'Table Date',    COUNT(*) FROM dbo.[Table Date];
GO
