-- BOM Interview Database Schema
-- This schema supports a BOM design change management system

USE master;
GO

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'BomInterview')
BEGIN
    CREATE DATABASE BomInterview;
END
GO

USE BomInterview;
GO

-- Table: Molds
-- Represents the top-level mold entity
CREATE TABLE Molds (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

-- Table: MoldParts
-- Represents individual parts that make up a mold
-- SystemVersion is system-controlled and strictly increasing per (MoldId, PartNo)
-- CustomerVersion is user-controlled text like "A", "B-1", "v1"
CREATE TABLE MoldParts (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    MoldId INT NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    PartNo NVARCHAR(50) NOT NULL,
    RawSpec NVARCHAR(100) NOT NULL,           -- e.g., "20*40.5*30" or "D20*40L"
    Material NVARCHAR(50) NOT NULL,
    CustomerVersion NVARCHAR(20) NOT NULL,     -- User-provided version like "A", "B-1"
    SystemVersion INT NOT NULL,                -- System-controlled, strictly increasing
    Quantity INT NOT NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_MoldParts_Molds FOREIGN KEY (MoldId) REFERENCES Molds(Id),
    CONSTRAINT UQ_MoldPart_Version UNIQUE(MoldId, PartNo, SystemVersion)
);
GO

-- Index for efficient "current version" queries
CREATE INDEX IX_MoldParts_CurrentVersion
ON MoldParts(MoldId, PartNo, SystemVersion DESC)
WHERE IsDeleted = 0;
GO

-- Table: MoldPartSpecs
-- Parsed specifications stored separately (leaky normalization - intentional for legacy)
CREATE TABLE MoldPartSpecs (
    MoldPartId INT PRIMARY KEY,
    IsCylinder BIT NOT NULL,
    OrderedDimension NVARCHAR(200) NOT NULL,   -- Stored as CSV like "20,30,40.5"
    CONSTRAINT FK_Specs_MoldParts FOREIGN KEY (MoldPartId) REFERENCES MoldParts(Id) ON DELETE CASCADE
);
GO

-- Table: ReleaseOrders
-- Represents a batch of changes to the BOM
CREATE TABLE ReleaseOrders (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    MoldId INT NOT NULL,
    ReleaseReason NVARCHAR(30) NOT NULL,       -- NewRelease | FactoryDesignChange | CustomerDesignChange
    ReleasedBy NVARCHAR(100) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_RO_Molds FOREIGN KEY (MoldId) REFERENCES Molds(Id),
    CONSTRAINT CK_ReleaseReason CHECK (ReleaseReason IN ('NewRelease', 'FactoryDesignChange', 'CustomerDesignChange'))
);
GO

-- Table: ReleaseOrderItems
-- Individual Create/Update/Delete actions within a ReleaseOrder
CREATE TABLE ReleaseOrderItems (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ReleaseOrderId INT NOT NULL,
    Action NVARCHAR(10) NOT NULL,              -- Create | Update | Delete
    TargetPartId INT NULL,                     -- NULL for Create, populated for Update/Delete
    Name NVARCHAR(200) NULL,
    PartNo NVARCHAR(50) NULL,
    RawSpec NVARCHAR(100) NULL,
    Material NVARCHAR(50) NULL,
    CustomerVersion NVARCHAR(20) NULL,
    Quantity INT NULL,
    CONSTRAINT FK_ROI_RO FOREIGN KEY (ReleaseOrderId) REFERENCES ReleaseOrders(Id) ON DELETE CASCADE,
    CONSTRAINT CK_Action CHECK (Action IN ('Create', 'Update', 'Delete'))
);
GO

PRINT 'Schema created successfully';
GO
