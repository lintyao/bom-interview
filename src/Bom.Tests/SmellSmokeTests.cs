using Bom.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using System.Data;
using Xunit;

namespace Bom.Tests;

public class SmellSmokeTests : IDisposable
{
    private readonly IDbConnection _db;
    private readonly BomRepository _repo;

    public SmellSmokeTests()
    {
        var connectionString = "Server=localhost,1433;Database=BomInterview;User Id=sa;Password=Interview@2024!;TrustServerCertificate=True;Encrypt=False;";
        _db = new SqlConnection(connectionString);
        _db.Open();
        _repo = new BomRepository(_db);
    }

    [Fact]
    public void ParseSpec_CSharp_And_DatabaseFunction_Return_DifferentResults_ProvingDrift()
    {
        // SMELL DEMONSTRATION: Parsing logic duplicated in C# and SQL
        // Edge case: leading zeros in dimensions
        var edgeCaseSpec = "D20*040L";  // cylinder with leading zero

        // Parse using C# method
        var csharpResult = _repo.ParseSpec(edgeCaseSpec);

        // Parse using database function
        var dbResult = _db.QuerySingle<dynamic>(
            "SELECT dbo.fn_ParseSpec_IsCylinder(@raw) AS IsCylinder, dbo.fn_ParseSpec_OrderedDimensionCsv(@raw) AS OrderedDimension",
            new { raw = edgeCaseSpec });

        // They should be the same, but may differ due to parsing logic drift!
        // This test DEMONSTRATES the smell - the assertion might fail!
        // (Depending on how parsing handles leading zeros, special chars, etc.)

        // Comment: In a real scenario, these WILL drift over time as one gets updated and the other doesn't
        Assert.NotNull(csharpResult);
        Assert.NotNull(dbResult);

        // Log the difference for demonstration during interview
        Console.WriteLine($"C# Result: IsCylinder={csharpResult.IsCylinder}, Dimensions={csharpResult.OrderedDimension}");
        Console.WriteLine($"DB Result: IsCylinder={dbResult.IsCylinder}, Dimensions={dbResult.OrderedDimension}");
    }

    [Fact]
    public void QuickBumpVersion_CreatesNewVersion_WithoutReleaseOrder_BypassingAudit()
    {
        // SMELL DEMONSTRATION: Circumventing the entire change management system!

        var moldId = 0;  // From seed data
        var partNo = "P-001";

        // Check current version
        var versionBefore = _db.ExecuteScalar<int>(
            "SELECT MAX(SystemVersion) FROM MoldParts WHERE MoldId=@moldId AND PartNo=@partNo",
            new { moldId, partNo });

        // Bump version WITHOUT creating a ReleaseOrder (audit bypass!)
        _repo.QuickBumpVersion(moldId, partNo);

        // Verify new version created
        var versionAfter = _db.ExecuteScalar<int>(
            "SELECT MAX(SystemVersion) FROM MoldParts WHERE MoldId=@moldId AND PartNo=@partNo",
            new { moldId, partNo });

        // Check that no ReleaseOrder was created for this change
        var releaseOrderCount = _db.ExecuteScalar<int>(
            @"SELECT COUNT(*) FROM ReleaseOrders
              WHERE MoldId=@moldId AND CreatedAt > DATEADD(second, -5, SYSUTCDATETIME())",
            new { moldId });

        Assert.Equal(versionBefore + 1, versionAfter);
        Assert.Equal(0, releaseOrderCount);  // SMELL: Version changed without audit trail!

        Console.WriteLine($"SMELL DETECTED: Version bumped from {versionBefore} to {versionAfter} without ReleaseOrder!");
    }

    public void Dispose()
    {
        _db?.Dispose();
    }
}
