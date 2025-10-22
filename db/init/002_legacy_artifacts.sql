-- Legacy Database Artifacts (INTENTIONAL ANTI-PATTERNS)
-- These represent business logic leaking into the database layer
-- DO NOT use these patterns in production code!

USE BomInterview;
GO

-- ============================================================================
-- ANTI-PATTERN 1: Business logic in database VIEW
-- ============================================================================
-- This view determines which parts are "current" by applying business rules
-- Problem: "Current version" is a business concept that should live in domain layer
CREATE VIEW vw_CurrentMoldParts AS
SELECT p.*
FROM MoldParts p
INNER JOIN (
    SELECT MoldId, PartNo, MAX(SystemVersion) AS MaxVersion
    FROM MoldParts
    WHERE IsDeleted = 0
    GROUP BY MoldId, PartNo
) latest ON latest.MoldId = p.MoldId
        AND latest.PartNo = p.PartNo
        AND latest.MaxVersion = p.SystemVersion
WHERE p.IsDeleted = 0;
GO

-- ============================================================================
-- ANTI-PATTERN 2: Business logic in SCALAR FUNCTIONS
-- ============================================================================
-- These functions parse specifications - domain logic in database!
-- Problem: Parsing rules should be in domain layer, testable, version-controlled

-- Function to determine if a spec represents a cylinder
CREATE FUNCTION dbo.fn_ParseSpec_IsCylinder(@raw NVARCHAR(100))
RETURNS BIT
AS
BEGIN
    DECLARE @result BIT = 0;

    -- Brittle parsing: assumes D prefix and L suffix for cylinders
    IF @raw LIKE 'D%L' OR @raw LIKE 'd%l'
        SET @result = 1;

    RETURN @result;
END;
GO

-- Function to parse and sort dimensions from spec string
CREATE FUNCTION dbo.fn_ParseSpec_OrderedDimensionCsv(@raw NVARCHAR(100))
RETURNS NVARCHAR(200)
AS
BEGIN
    DECLARE @result NVARCHAR(200);
    DECLARE @cleaned NVARCHAR(100) = @raw;

    -- Remove cylinder markers if present
    SET @cleaned = REPLACE(REPLACE(@cleaned, 'D', ''), 'd', '');
    SET @cleaned = REPLACE(REPLACE(@cleaned, 'L', ''), 'l', '');

    -- Naive implementation: just replace * with comma
    -- In reality this should parse, sort, and format - but doing that in SQL is a code smell!
    SET @result = REPLACE(@cleaned, '*', ',');

    RETURN @result;
END;
GO

-- ============================================================================
-- ANTI-PATTERN 3: Business logic and state mutations in STORED PROCEDURE
-- ============================================================================
-- This sproc mixes responsibilities:
-- - Parsing specs (business logic)
-- - Calculating next version (business rule)
-- - Mutating state (creates/updates/deletes parts)
-- - No transaction rollback on partial failures
-- - Uses cursor (performance issue)

CREATE PROCEDURE usp_ApplyReleaseOrder
    @ReleaseOrderId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @moldId INT;
    SELECT @moldId = MoldId FROM ReleaseOrders WHERE Id = @ReleaseOrderId;

    IF @moldId IS NULL
    BEGIN
        RAISERROR('ReleaseOrder not found', 16, 1);
        RETURN;
    END

    -- SMELL: Cursor-based processing (procedural, not set-based)
    DECLARE item_cursor CURSOR FOR
        SELECT Action, TargetPartId, Name, PartNo, RawSpec, Material, CustomerVersion, Quantity
        FROM ReleaseOrderItems
        WHERE ReleaseOrderId = @ReleaseOrderId;

    DECLARE @action NVARCHAR(10);
    DECLARE @targetId INT;
    DECLARE @name NVARCHAR(200);
    DECLARE @partNo NVARCHAR(50);
    DECLARE @rawSpec NVARCHAR(100);
    DECLARE @material NVARCHAR(50);
    DECLARE @custVersion NVARCHAR(20);
    DECLARE @quantity INT;

    OPEN item_cursor;

    FETCH NEXT FROM item_cursor INTO @action, @targetId, @name, @partNo, @rawSpec, @material, @custVersion, @quantity;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @action = 'Create'
        BEGIN
            -- SMELL: Business rule (version calculation) in database
            DECLARE @nextVersion INT;
            SELECT @nextVersion = ISNULL(MAX(SystemVersion), 0) + 1
            FROM MoldParts
            WHERE MoldId = @moldId AND PartNo = @partNo;

            -- Insert the new part
            INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
            VALUES (@moldId, @name, @partNo, @rawSpec, @material, @custVersion, @nextVersion, @quantity, 0);

            DECLARE @newPartId INT = SCOPE_IDENTITY();

            -- SMELL: Calling business logic functions in database
            INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
            VALUES (@newPartId,
                    dbo.fn_ParseSpec_IsCylinder(@rawSpec),
                    dbo.fn_ParseSpec_OrderedDimensionCsv(@rawSpec));
        END
        ELSE IF @action = 'Update'
        BEGIN
            -- SMELL: Copying data from "current" version (relies on view concept)
            DECLARE @currentMoldId INT, @currentPartNo NVARCHAR(50);
            SELECT @currentMoldId = MoldId, @currentPartNo = PartNo
            FROM MoldParts
            WHERE Id = @targetId;

            -- Calculate next version for this part
            DECLARE @nextUpdateVersion INT;
            SELECT @nextUpdateVersion = ISNULL(MAX(SystemVersion), 0) + 1
            FROM MoldParts
            WHERE MoldId = @currentMoldId AND PartNo = @currentPartNo;

            -- Create new version row (update = new row in append-only log)
            INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
            SELECT
                MoldId,
                ISNULL(@name, Name),
                ISNULL(@partNo, PartNo),
                ISNULL(@rawSpec, RawSpec),
                ISNULL(@material, Material),
                ISNULL(@custVersion, CustomerVersion),
                @nextUpdateVersion,
                ISNULL(@quantity, Quantity),
                0
            FROM MoldParts
            WHERE Id = @targetId;

            DECLARE @updatedPartId INT = SCOPE_IDENTITY();

            -- Parse and store spec (business logic in DB!)
            DECLARE @finalRawSpec NVARCHAR(100);
            SELECT @finalRawSpec = ISNULL(@rawSpec, RawSpec) FROM MoldParts WHERE Id = @targetId;

            INSERT INTO MoldPartSpecs (MoldPartId, IsCylinder, OrderedDimension)
            VALUES (@updatedPartId,
                    dbo.fn_ParseSpec_IsCylinder(@finalRawSpec),
                    dbo.fn_ParseSpec_OrderedDimensionCsv(@finalRawSpec));
        END
        ELSE IF @action = 'Delete'
        BEGIN
            -- SMELL: Soft delete implementation detail exposed
            UPDATE MoldParts
            SET IsDeleted = 1
            WHERE Id = @targetId;
        END

        FETCH NEXT FROM item_cursor INTO @action, @targetId, @name, @partNo, @rawSpec, @material, @custVersion, @quantity;
    END

    CLOSE item_cursor;
    DEALLOCATE item_cursor;

    -- SMELL: No clear return value or error handling
    PRINT 'Release order applied';
END;
GO

PRINT 'Legacy artifacts created (intentional anti-patterns for interview)';
GO
