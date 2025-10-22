# Code Templates for Legacy Implementation

These are the exact anti-pattern implementations needed for the main branch.

## BomRepository.cs Template (GOD CLASS - INTENTIONAL!)

```csharp
// File: src/Bom.Data/BomRepository.cs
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
```

## DTOs (Anemic Models)

```csharp
// File: src/Bom.Data/MoldPartDto.cs
namespace Bom.Data;

public class MoldPartDto
{
    public int Id { get; set; }
    public int MoldId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string PartNo { get; set; } = string.Empty;
    public string RawSpec { get; set; } = string.Empty;
    public string Material { get; set; } = string.Empty;
    public string CustomerVersion { get; set; } = string.Empty;
    public int SystemVersion { get; set; }
    public int Quantity { get; set; }
    public bool IsDeleted { get; set; }

    // From MoldPartSpecs join
    public bool IsCylinder { get; set; }
    public string OrderedDimension { get; set; } = string.Empty;  // CSV string
}
```

```csharp
// File: src/Bom.Data/SpecDto.cs
namespace Bom.Data;

public class SpecDto
{
    public bool IsCylinder { get; set; }
    public string OrderedDimension { get; set; } = string.Empty;  // CSV string
}
```

```csharp
// File: src/Bom.Data/ReleaseOrderDto.cs
namespace Bom.Data;

public class ReleaseOrderDto
{
    public int Id { get; set; }
    public int MoldId { get; set; }
    public string ReleaseReason { get; set; } = string.Empty;
    public string ReleasedBy { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}
```

```csharp
// File: src/Bom.Data/ReleaseOrderItemDto.cs
namespace Bom.Data;

public class ReleaseOrderItemDto
{
    public int Id { get; set; }
    public int ReleaseOrderId { get; set; }
    public string Action { get; set; } = string.Empty;  // Create | Update | Delete
    public int? TargetPartId { get; set; }
    public string? Name { get; set; }
    public string? PartNo { get; set; }
    public string? RawSpec { get; set; }
    public string? Material { get; set; }
    public string? CustomerVersion { get; set; }
    public int? Quantity { get; set; }
}
```

## API Program.cs Template

```csharp
// File: src/Bom.Api/Program.cs
using Bom.Data;
using Microsoft.Data.SqlClient;
using System.Data;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// SMELL: Registering raw IDbConnection (no abstraction, tight coupling to SQL Server)
builder.Services.AddScoped<IDbConnection>(sp =>
    new SqlConnection(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddScoped<BomRepository>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Legacy endpoints demonstrating anti-patterns

app.MapGet("/legacy/molds/{moldId}/parts/current", (int moldId, BomRepository repo) =>
{
    var parts = repo.GetCurrentParts(moldId);
    return Results.Ok(parts);
})
.WithName("GetCurrentParts")
.WithOpenApi();

app.MapPost("/legacy/release-orders/{id}/apply", (int id, BomRepository repo) =>
{
    repo.ApplyReleaseOrder(id);
    return Results.Ok(new { message = "Release order applied via stored procedure" });
})
.WithName("ApplyReleaseOrder")
.WithOpenApi();

app.MapPost("/legacy/spec/parse", (ParseSpecRequest request, BomRepository repo) =>
{
    var spec = repo.ParseSpec(request.Raw);
    return Results.Ok(spec);
})
.WithName("ParseSpec")
.WithOpenApi();

app.MapPost("/legacy/quick-bump", (QuickBumpRequest request, BomRepository repo) =>
{
    repo.QuickBumpVersion(request.MoldId, request.PartNo);
    return Results.Ok(new { message = "Version bumped without release order (AUDIT BYPASS!)" });
})
.WithName("QuickBumpVersion")
.WithOpenApi();

app.Run();

// Request models
record ParseSpecRequest(string Raw);
record QuickBumpRequest(int MoldId, string PartNo);
```

## appsettings.json

```json
{
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*",
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost,1433;Database=BomInterview;User Id=sa;Password=Interview@2024!;TrustServerCertificate=True;Encrypt=False;"
  }
}
```

## Smoke Tests Template

```csharp
// File: src/Bom.Tests/SmellSmokeTests.cs
using Bom.Data;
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

        var moldId = 1;  // From seed data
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
```

## Project References & Packages

After creating projects, run:

```bash
# In src/Bom.Data/
dotnet add package Dapper
dotnet add package Microsoft.Data.SqlClient

# In src/Bom.Api/
dotnet add package Dapper
dotnet add package Microsoft.Data.SqlClient
dotnet add reference ../Bom.Data/Bom.Data.csproj

# In src/Bom.Tests/
dotnet add reference ../Bom.Data/Bom.Data.csproj
```

## Key Anti-Patterns to Emphasize in Comments

1. **BomRepository.GetCurrentParts**: Queries view (business logic in DB)
2. **BomRepository.ApplyReleaseOrder**: Calls sproc (domain logic in DB)
3. **BomRepository.ParseSpec**: Duplicates DB function (drift risk)
4. **BomRepository.QuickBumpVersion**: Bypasses ReleaseOrder (audit failure)
5. **DTOs everywhere**: No domain model (anemic domain)
6. **IDbConnection in DI**: Tight coupling to SQL Server
7. **No interfaces**: Hard to test, hard to swap implementations
8. **Mixed concerns**: Repository does queries + commands + parsing

---

**These templates are INTENTIONALLY BAD CODE for interview purposes!**

Copy-paste these into your projects, then test:
```bash
./scripts/run-all.sh
cd src/Bom.Api && dotnet run
# In another terminal:
cd src/Bom.Tests && dotnet test
```
