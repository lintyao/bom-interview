// ANTI-PATTERN: God repository mixing queries, commands, parsing, and business logic

using Dapper;
using System.Data;

namespace Bom.Data;

public class BomRepository
{
    private readonly IDbConnection _db;

    public BomRepository(IDbConnection db) => _db = db;

    // SMELL: Queries business view, mixes data access with presentation concerns
    public IEnumerable<MoldPartDto> GetCurrentParts(int moldId)
    {
        var sql = @"
            SELECT p.*, s.IsCylinder, s.OrderedDimension
            FROM vw_CurrentMoldParts p
            LEFT JOIN MoldPartSpecs s ON s.MoldPartId = p.Id
            WHERE p.MoldId = @moldId
            ORDER BY p.PartNo";

        return _db.Query<MoldPartDto>(sql, new { moldId });
    }

    // SMELL: Delegates all business logic to stored procedure
    // No domain model, no validation, no testability
    public void ApplyReleaseOrder(int releaseOrderId)
    {
        _db.Execute("EXEC usp_ApplyReleaseOrder @ReleaseOrderId",
            new { ReleaseOrderId = releaseOrderId });
    }

    // SMELL: Business logic (parsing) in repository layer
    // This logic is DUPLICATED in database functions (drift risk!)
    public SpecDto ParseSpec(string raw)
    {
        // Naive parsing logic that may drift from DB implementation
        var isCylinder = raw.StartsWith("D", StringComparison.OrdinalIgnoreCase) &&
                         raw.EndsWith("L", StringComparison.OrdinalIgnoreCase);

        var cleaned = raw.Replace("D", "").Replace("d", "")
                         .Replace("L", "").Replace("l", "");

        var parts = cleaned.Split('*');
        var dimensions = parts.Select(p => decimal.Parse(p.Trim()))
                              .OrderBy(d => d)
                              .ToArray();

        return new SpecDto
        {
            IsCylinder = isCylinder,
            OrderedDimension = string.Join(",", dimensions)
        };
    }

    // SMELL: Major audit bypass! Creates new version without ReleaseOrder
    // Circumvents entire change management system
    public void QuickBumpVersion(int moldId, string partNo)
    {
        // Calculate next version directly in repository (business rule leakage!)
        var nextVersion = _db.ExecuteScalar<int>(
            @"SELECT ISNULL(MAX(SystemVersion), 0) + 1
              FROM MoldParts
              WHERE MoldId = @moldId AND PartNo = @partNo",
            new { moldId, partNo });

        // Clone current version without going through ReleaseOrder
        _db.Execute(@"
            INSERT INTO MoldParts (MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, SystemVersion, Quantity, IsDeleted)
            SELECT MoldId, Name, PartNo, RawSpec, Material, CustomerVersion, @nextVersion, Quantity, 0
            FROM vw_CurrentMoldParts
            WHERE MoldId = @moldId AND PartNo = @partNo",
            new { moldId, partNo, nextVersion });
    }
}
