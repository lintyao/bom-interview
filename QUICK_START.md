# Quick Start for Next Agent

## Situation

BOM interview repository is ~50% complete. The database schema and SQL anti-patterns are done, but .NET projects have a directory nesting issue that needs to be fixed before continuing.

## What to do NOW

```bash
# 1. You're already in the right directory (/Users/dustinul6/wdmis-projects/bom-interview)

# 2. Fix the project structure (there's a nesting issue in src/)
# Check current state:
find src -type d -maxdepth 3

# 3. Clean and recreate projects properly:
rm -rf src
mkdir -p src

dotnet new classlib -f net8.0 -o src/Bom.Data
dotnet new webapi -f net8.0 --use-minimal-apis -o src/Bom.Api
dotnet new xunit -f net8.0 -o src/Bom.Tests

# 4. Add NuGet packages:
cd src/Bom.Data
dotnet add package Dapper
dotnet add package Microsoft.Data.SqlClient

cd ../Bom.Api
dotnet add package Dapper
dotnet add package Microsoft.Data.SqlClient
dotnet add reference ../Bom.Data/Bom.Data.csproj

cd ../Bom.Tests
dotnet add reference ../Bom.Data/Bom.Data.csproj
dotnet add reference ../Bom.Api/Bom.Api.csproj

cd ../..  # Back to repo root
```

## Next: Implement Legacy Code (Intentional Anti-Patterns!)

### 1. Create `src/Bom.Data/BomRepository.cs`

This is a **GOD CLASS** with 4 anti-pattern methods. See `HANDOFF.md` section "Implement Bom.Data (Legacy god repository)" for detailed implementation requirements.

Key methods:
- `GetCurrentParts(int moldId)` - queries the VIEW
- `ApplyReleaseOrder(int id)` - calls the SPROC
- `ParseSpec(string raw)` - duplicates DB parsing (DRIFT!)
- `QuickBumpVersion(moldId, partNo)` - bypasses audit trail (MAJOR SMELL!)

### 2. Create DTOs in `src/Bom.Data/`

- `MoldPartDto`
- `SpecDto`
- `ReleaseOrderDto`
- `ReleaseOrderItemDto`

### 3. Create API in `src/Bom.Api/Program.cs`

4 endpoints under `/legacy/`:
- `GET /legacy/molds/{moldId}/parts/current`
- `POST /legacy/release-orders/{id}/apply`
- `POST /legacy/spec/parse`
- `POST /legacy/quick-bump`

### 4. Create Tests in `src/Bom.Tests/SmellSmokeTests.cs`

Tests that **prove the smells exist**:
- ParseSpec C# vs DB function return different values
- QuickBumpVersion creates version without ReleaseOrder

## Full Details

- **HANDOFF.md** - Complete context, all requirements, domain model, business rules
- **TODO.md** - Task checklist
- **Database files** - Already done in `db/init/`
- **Scripts** - Already created in `scripts/` (need chmod +x later)

## Working Directory

You should be in: `/Users/dustinul6/wdmis-projects/bom-interview`

The `src/Bom.Data` directory exists but is in the wrong location. The `cd` command earlier was in `/Users/dustinul6/wdmis-projects/bom-interview/src/Bom.Data` when running `dotnet new`, which caused nesting.

## Important Reminders

- This is for a **2-hour interview**
- All smells are **INTENTIONAL** (comment them as anti-patterns)
- Main branch = BAD code
- Refactor branch = GOOD code (not started yet)
- Candidate should NOT see refactor branch during interview

## Questions?

Read `HANDOFF.md` - it has everything including:
- Domain model
- Business rules
- Database schema explanation
- Code examples for both legacy and clean implementations
- Interview flow
- Evaluation criteria

---

**Start here**: Fix the project structure, then implement BomRepository.cs
