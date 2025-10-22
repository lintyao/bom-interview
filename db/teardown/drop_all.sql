-- Teardown Script for BOM Interview Database
-- Drops all objects in reverse dependency order

USE BomInterview;
GO

PRINT 'Dropping database objects...';
GO

-- Drop stored procedures
IF OBJECT_ID('dbo.usp_ApplyReleaseOrder', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_ApplyReleaseOrder;
GO

-- Drop functions
IF OBJECT_ID('dbo.fn_ParseSpec_OrderedDimensionCsv', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_ParseSpec_OrderedDimensionCsv;
GO

IF OBJECT_ID('dbo.fn_ParseSpec_IsCylinder', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_ParseSpec_IsCylinder;
GO

-- Drop views
IF OBJECT_ID('dbo.vw_CurrentMoldParts', 'V') IS NOT NULL
    DROP VIEW dbo.vw_CurrentMoldParts;
GO

-- Drop tables (in reverse dependency order)
IF OBJECT_ID('dbo.ReleaseOrderItems', 'U') IS NOT NULL
    DROP TABLE dbo.ReleaseOrderItems;
GO

IF OBJECT_ID('dbo.ReleaseOrders', 'U') IS NOT NULL
    DROP TABLE dbo.ReleaseOrders;
GO

IF OBJECT_ID('dbo.MoldPartSpecs', 'U') IS NOT NULL
    DROP TABLE dbo.MoldPartSpecs;
GO

IF OBJECT_ID('dbo.MoldParts', 'U') IS NOT NULL
    DROP TABLE dbo.MoldParts;
GO

IF OBJECT_ID('dbo.Molds', 'U') IS NOT NULL
    DROP TABLE dbo.Molds;
GO

PRINT 'All objects dropped successfully';
GO

-- Optionally drop the database itself
-- USE master;
-- GO
-- IF EXISTS (SELECT * FROM sys.databases WHERE name = 'BomInterview')
-- BEGIN
--     ALTER DATABASE BomInterview SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
--     DROP DATABASE BomInterview;
--     PRINT 'Database dropped';
-- END
-- GO
