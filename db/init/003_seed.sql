-- Seed Data for BOM Interview
-- Creates sample mold, parts, and release orders to demonstrate the system

USE BomInterview;
GO

-- Clean up any existing data
DELETE FROM ReleaseOrderItems;
DELETE FROM ReleaseOrders;
DELETE FROM MoldPartSpecs;
DELETE FROM MoldParts;
DELETE FROM Molds;
DBCC CHECKIDENT ('Molds', RESEED, 0);
DBCC CHECKIDENT ('MoldParts', RESEED, 0);
DBCC CHECKIDENT ('ReleaseOrders', RESEED, 0);
DBCC CHECKIDENT ('ReleaseOrderItems', RESEED, 0);
GO

-- ============================================================================
-- Mold Data
-- ============================================================================
INSERT INTO Molds (Name) VALUES ('Injection Mold A');
GO

DECLARE @moldId INT = SCOPE_IDENTITY();

-- ============================================================================
-- Initial Parts (via direct insert to bootstrap)
-- In production, these should go through ReleaseOrders
-- ============================================================================

-- Part 1: Core Block (box spec)
INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
VALUES (@moldId, 'Core Block', 'P-001', '100*200*150', 'S136', 'A', 1, 1, 0);

INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
VALUES (SCOPE_IDENTITY(), 0, '100,150,200');

-- Part 2: Ejector Pin (cylinder spec)
INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
VALUES (@moldId, 'Ejector Pin', 'P-002', 'D20*100L', 'SKD61', 'A', 1, 4, 0);

INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
VALUES (SCOPE_IDENTITY(), 1, '20*100');

-- Part 3: Cavity Insert (box spec)
INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
VALUES (@moldId, 'Cavity Insert', 'P-003', '50*75*25', 'NAK80', 'A', 1, 2, 0);

INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
VALUES (SCOPE_IDENTITY(), 0, '25,50,75');

-- ============================================================================
-- Version 2 of Part P-001 (simulating a customer design change)
-- ============================================================================
INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
VALUES (@moldId, 'Core Block', 'P-001', '100*200*160', 'S136', 'B', 2, 1, 0);

INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
VALUES (SCOPE_IDENTITY(), 0, '100,160,200');

-- ============================================================================
-- Release Orders (audit trail)
-- ============================================================================

-- Release Order 1: Initial release
INSERT INTO ReleaseOrders (MoldId, ReleaseReason, ReleasedBy)
VALUES (@moldId, 'NewRelease', 'john.doe@example.com');

DECLARE @ro1Id INT = SCOPE_IDENTITY();

INSERT INTO ReleaseOrderItems (ReleaseOrderId, Action, TargetPartId, Name, PartNo, RawSpec, Material, CustomerVersion, Quantity)
VALUES
    (@ro1Id, 'Create', NULL, 'Core Block', 'P-001', '100*200*150', 'S136', 'A', 1),
    (@ro1Id, 'Create', NULL, 'Ejector Pin', 'P-002', 'D20*100L', 'SKD61', 'A', 4),
    (@ro1Id, 'Create', NULL, 'Cavity Insert', 'P-003', '50*75*25', 'NAK80', 'A', 2);

-- Release Order 2: Customer design change for P-001
INSERT INTO ReleaseOrders (MoldId, ReleaseReason, ReleasedBy)
VALUES (@moldId, 'CustomerDesignChange', 'jane.smith@example.com');

DECLARE @ro2Id INT = SCOPE_IDENTITY();

-- Get the current part ID for P-001 (version 1)
DECLARE @p001v1Id INT;
SELECT @p001v1Id = Id FROM MoldParts WHERE MoldId = @moldId AND PartNo = 'P-001' AND SystemVersion = 1;

INSERT INTO ReleaseOrderItems (ReleaseOrderId, Action, TargetPartId, Name, PartNo, RawSpec, Material, CustomerVersion, Quantity)
VALUES (@ro2Id, 'Update', @p001v1Id, NULL, NULL, '100*200*160', NULL, 'B', NULL);

GO

-- ============================================================================
-- Verification Queries
-- ============================================================================
PRINT 'Seed data inserted successfully';
PRINT '';
PRINT 'Current parts (using legacy view):';
SELECT Id, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity
FROM vw_CurrentMoldParts
ORDER BY PartNo;
GO

PRINT '';
PRINT 'All parts with version history:';
SELECT Id, Name, PartNo, SystemVersion, CustomerVersion, RawSpec, IsDeleted
FROM MoldParts
ORDER BY PartNo, SystemVersion;
GO

PRINT '';
PRINT 'Release orders:';
SELECT ro.Id, ro.ReleaseReason, ro.ReleasedBy, ro.CreatedAt, COUNT(roi.Id) AS ItemCount
FROM ReleaseOrders ro
LEFT JOIN ReleaseOrderItems roi ON roi.ReleaseOrderId = ro.Id
GROUP BY ro.Id, ro.ReleaseReason, ro.ReleasedBy, ro.CreatedAt
ORDER BY ro.Id;
GO
