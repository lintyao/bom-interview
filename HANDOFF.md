# BOM Interview Repository - Development Handoff

## Project Overview

This repository is being created for a backend developer interview. It contains a **BOM (Bill of Materials) Design Change Management System** with two implementations:

- **`main` branch (LEGACY/BAD)**: Intentionally poor code with anti-patterns (Dapper god repository, business logic in SQL)
- **`refactor` branch (GOOD)**: Clean architecture implementation (Domain/Application/Infrastructure layers)

The candidate will start on the `main` branch and refactor toward clean architecture principles without seeing the `refactor` branch.

## Project Specifications

### Tech Stack
- .NET 8
- Dapper (data access)
- SQL Server 2022 (Docker)
- xUnit (testing)
- Minimal APIs

### Database Credentials
- Host: localhost:1433
- Database: BomInterview
- Username: sa
- Password: Interview@2024!

## Domain Model

### Core Entities

**Mold**
- Id
- Name

**MoldPart** (version-controlled, append-only)
- Id
- MoldId
- Name
- PartNo
- RawSpec (e.g., "20*40.5*30" for box, "D20*40L" for cylinder)
- Material
- CustomerVersion (user text: "A", "B-1", "v1")
- SystemVersion (system-controlled, strictly increasing per MoldId+PartNo)
- Quantity
- IsDeleted (soft delete)

**Spec** (parsed from RawSpec)
- IsCylinder (bool)
- OrderedDimension (array of decimals, sorted ascending)

**ReleaseOrder** (audit trail for all BOM changes)
- Id
- MoldId
- ReleaseReason (NewRelease | FactoryDesignChange | CustomerDesignChange)
- ReleasedBy
- CreatedAt

**ReleaseOrderItem**
- Action (Create | Update | Delete)
- TargetPartId (null for Create)
- Name, PartNo, RawSpec, Material, CustomerVersion, Quantity

### Business Rules

1. **All BOM mutations go through ReleaseOrders** (no direct edits)
2. **SystemVersion** is strictly increasing per (MoldId, PartNo) - controlled by system
3. **CustomerVersion** is user-provided text (not used for ordering)
4. **Spec parsing**:
   - Box: "20*40.5*30" → OrderedDimension: [20, 30, 40.5] (sorted), IsCylinder: false
   - Cylinder: "D20*40L" → OrderedDimension: [20, 40], IsCylinder: true
5. **Updates create new version rows** (append-only, version history preserved)
6. **Deletes are soft** (IsDeleted=1)

## Current Progress

### ✅ Completed Tasks

1. ✅ Git repository initialized (main branch created)
2. ✅ Directory structure created
3. ✅ Docker Compose setup (SQL Server 2022)
4. ✅ `.gitignore` created
5. ✅ Database schema created (`db/init/001_schema.sql`)
6. ✅ Legacy anti-pattern SQL artifacts created (`db/init/002_legacy_artifacts.sql`):
   - View: `vw_CurrentMoldParts` (business logic in DB)
   - Functions: `fn_ParseSpec_IsCylinder`, `fn_ParseSpec_OrderedDimensionCsv`
   - Stored Proc: `usp_ApplyReleaseOrder` (mutations + cursor + business rules)
7. ✅ Seed data created (`db/init/003_seed.sql`)
8. ✅ Teardown script created (`db/teardown/drop_all.sql`)
9. ✅ Shell scripts created (not yet executable):
   - `scripts/wait-for-sql.sh`
   - `scripts/migrate.sh`
   - `scripts/seed.sh`
   - `scripts/reset-db.sh`
   - `scripts/run-all.sh`

### 🚧 In Progress

**Implement legacy bad code (Dapper god repository)**
- .NET projects were created but in wrong nested directory structure
- Need to fix directory structure and recreate projects properly

### 📋 Remaining Tasks (Main Branch - Legacy/Bad Code)

1. **Fix .NET project structure**
   - Projects should be directly under `src/` not nested
   - Create: `src/Bom.Data`, `src/Bom.Api`, `src/Bom.Tests`

2. **Implement Bom.Data (Legacy god repository)**
   - Add NuGet: Dapper, Microsoft.Data.SqlClient
   - Create DTOs: `MoldPartDto`, `SpecDto`, `ReleaseOrderDto`, `ReleaseOrderItemDto`, `OrderListRow`
   - Create `BomRepository.cs` with 4 anti-pattern methods:
     - `IEnumerable<MoldPartDto> GetCurrentParts(int moldId)` - queries view + joins specs
     - `void ApplyReleaseOrder(int releaseOrderId)` - executes sproc
     - `SpecDto ParseSpec(string raw)` - duplicates DB parsing logic in C#
     - `void QuickBumpVersion(int moldId, string partNo)` - bypasses ReleaseOrder (major smell!)

3. **Implement Bom.Api (Legacy endpoints)**
   - Add project reference to Bom.Data
   - Add NuGet: Dapper, Microsoft.Data.SqlClient
   - Register `IDbConnection` (scoped) in DI
   - Create endpoints:
     - `GET /legacy/molds/{moldId}/parts/current`
     - `POST /legacy/release-orders/{id}/apply`
     - `POST /legacy/spec/parse { raw: "..." }`
     - `POST /legacy/quick-bump { moldId, partNo }`
   - `appsettings.json` with connection string

4. **Implement Bom.Tests (Smell smoke tests)**
   - Add project references to Bom.Data and Bom.Api
   - Create `SmellSmokeTests.cs`:
     - Test: ParseSpec C# vs DB function return different values (drift)
     - Test: QuickBumpVersion creates version without ReleaseOrder (audit bypass)
   - Purpose: Make smells obvious and reproducible

5. **Create documentation**
   - `README.md` - Quickstart, prerequisites, one-command setup
   - `walkthrough.md` - How to demonstrate each smell:
     - ParseSpec drift with edge cases ("D20*040L", "20*30*20")
     - QuickBumpVersion audit bypass
     - Sproc mixed responsibilities
   - `scorecard.md` - Interviewer evaluation rubric (1-5 scale):
     - Smell identification (specificity & risk)
     - Refactor sequencing & safety
     - Domain invariants ownership
     - Test design & isolation
     - Communication & trade-offs

6. **Make scripts executable**
   - `chmod +x scripts/*.sh`

7. **Test the setup end-to-end**
   - Run `./scripts/run-all.sh`
   - Verify database created and seeded
   - Run API and test endpoints
   - Run tests

8. **Commit main branch**
   - Git add all files
   - Commit: "Initial legacy implementation with intentional anti-patterns"

### 📋 Remaining Tasks (Refactor Branch - Clean Code)

9. **Create refactor branch**
   - `git checkout -b refactor`

10. **Reorganize for clean architecture**
    - Create structure:
      ```
      src/
        Bom.Domain/
        Bom.Application/
        Bom.Infrastructure/
        Bom.Api/
      tests/
        Bom.Domain.Tests/
        Bom.Application.Tests/
        Bom.Infrastructure.Tests/
      ```

11. **Implement Domain layer**
    - Entities: `Mold.cs`, `MoldPart.cs`
    - Value objects: `Spec.cs`, `ReleaseReason.cs`, `ReleaseAction.cs`
    - Services: `SpecParser.cs` (static, pure parsing logic)
    - Example `MoldPart.cs`:
      ```csharp
      public class MoldPart {
        public int MoldId { get; }
        public string PartNo { get; }
        public int SystemVersion { get; private set; }
        public string Name { get; private set; }
        public Spec Spec { get; private set; }
        public string Material { get; private set; }
        public int Quantity { get; private set; }

        public MoldPart WithUpdates(...) {
          return new MoldPart(..., SystemVersion + 1, ...);
        }
      }
      ```
    - Example `SpecParser.cs`:
      ```csharp
      public static class SpecParser {
        public static Spec Parse(string raw) {
          var isCyl = raw.StartsWith("D") && raw.EndsWith("L");
          // Parse, sort dimensions
          return new Spec(isCyl, sortedDimensions);
        }
      }
      ```

12. **Implement Application layer**
    - Interfaces: `IMoldPartRepository`, `IUnitOfWork`
    - Use cases:
      - `ApplyReleaseOrderHandler.cs` - coordinates Create/Update/Delete
      - `GetCurrentBomQuery.cs` - returns current parts
    - Example handler:
      ```csharp
      public class ApplyReleaseOrderHandler {
        public async Task Handle(ReleaseOrderDto ro) {
          foreach (var item in ro.Items) {
            if (item.Action == Create) {
              var nextV = await _repo.GetNextSystemVersion(...);
              var part = new MoldPart(..., nextV, ...);
              await _repo.Save(part);
            }
            // Update, Delete...
          }
        }
      }
      ```

13. **Implement Infrastructure layer**
    - `DapperMoldPartRepository.cs` - implements `IMoldPartRepository`
    - Methods (mapping only, NO business logic):
      - `GetCurrent(int moldId, string partNo)` - ORDER BY SystemVersion DESC TOP 1
      - `GetCurrentByMold(int moldId)` - use ROW_NUMBER() or multi-query
      - `GetNextSystemVersion(int moldId, string partNo)` - MAX + 1
      - `Save(MoldPart)` - INSERT row
      - `SoftDelete(int partId)` - UPDATE IsDeleted=1
    - Uses `SpecParser.Parse()` for mapping RawSpec to Spec
    - NO calls to views/functions/sprocs

14. **Implement clean API**
    - Endpoints:
      - `GET /molds/{moldId}/parts/current`
      - `POST /release-orders/apply { moldId, releaseReason, releasedBy, items: [...] }`
      - `POST /spec/parse { raw: "..." }`
    - Wires Application + Infrastructure via DI

15. **Implement comprehensive tests**
    - **Bom.Domain.Tests**:
      - `SpecParserTests`: box cases, cylinder cases, sorting, edge cases
      - `MoldPartTests`: version increments, WithUpdates preserves invariants
    - **Bom.Application.Tests**:
      - `ApplyReleaseOrderHandlerTests` with fake repository:
        - Create action → version 1
        - Update action → version increments
        - Delete action → soft delete
    - **Bom.Infrastructure.Tests**:
      - Integration tests against real SQL:
        - `GetCurrentByMold` returns correct versions
        - `Save` then `GetCurrent` shows append-only
        - No dependency on views/functions

16. **Update documentation for refactor branch**
    - Update `README.md` with clean architecture structure
    - Add architecture diagram (optional)

17. **Commit refactor branch**
    - Git add all files
    - Commit: "Clean architecture refactor with domain-driven design"

18. **Final verification**
    - Candidate on `main` branch sees only bad code
    - Candidate cannot see `refactor` branch (hidden reference)
    - Both implementations work end-to-end
    - Tests pass on both branches

## Key Anti-Patterns to Showcase (Main Branch)

1. **Business logic in database** (view, functions, sproc)
2. **Duplicated parsing logic** (DB functions + C# method)
3. **God repository** (queries, commands, parsing, versioning mixed)
4. **Anemic domain** (only DTOs, no domain model)
5. **Coupling to DB artifacts** (views/sprocs as "domain")
6. **Cursor-based mutations** (procedural, not set-based)
7. **Soft delete implementation exposed** (leaky abstraction)
8. **Audit bypass** (QuickBumpVersion circumvents ReleaseOrder)
9. **No CQRS** (commands and queries mixed)
10. **Poor testability** (requires DB for all tests)

## Interview Flow

1. **Candidate reviews main branch** (15 mins)
2. **Identify smells** - name and explain risks (10-15 mins)
3. **Design target architecture** - whiteboard layers (15-20 mins)
4. **Hands-on refactor** - extract domain, split concerns (25-30 mins)
5. **Add tests** - unit tests for domain, use cases (10-15 mins)

## Directory Structure (Current State)

```
bom-interview/
├── .git/
├── .gitignore
├── docker-compose.yml
├── HANDOFF.md (this file)
├── db/
│   ├── init/
│   │   ├── 001_schema.sql ✅
│   │   ├── 002_legacy_artifacts.sql ✅
│   │   └── 003_seed.sql ✅
│   └── teardown/
│       └── drop_all.sql ✅
├── scripts/ ⚠️ (created but not executable yet)
│   ├── wait-for-sql.sh
│   ├── migrate.sh
│   ├── seed.sh
│   ├── reset-db.sh
│   └── run-all.sh
└── src/ ⚠️ (project structure needs fixing)
    └── (currently in wrong nested structure)
```

## Next Immediate Steps

1. **Fix current directory nesting issue**:
   - Ensure `src/` contains directly: `Bom.Data/`, `Bom.Api/`, `Bom.Tests/`
   - Not nested like `src/Bom.Data/src/Bom.Api/`

2. **Create .NET projects**:
   ```bash
   dotnet new classlib -f net8.0 -o src/Bom.Data
   dotnet new webapi -f net8.0 --use-minimal-apis -o src/Bom.Api
   dotnet new xunit -f net8.0 -o src/Bom.Tests
   ```

3. **Add NuGet packages**:
   ```bash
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
   ```

4. **Implement BomRepository (god class with 4 methods)**

5. **Implement API endpoints**

6. **Write smoke tests**

7. **Make scripts executable and test**

## Important Notes

- **The `refactor` branch must remain hidden from candidates** - they should not be able to see it during the interview
- **All smells are intentional** - comments in code should indicate "ANTI-PATTERN" or "CODE SMELL"
- **Documentation should guide interviewers** - clear rubric for evaluation
- **Both implementations must work** - can't have the candidate refactor broken code
- **Keep it focused** - this is a 2-hour interview exercise, not a production system

## Reference: Original Conversation Context

This repository is based on a detailed conversation about creating an interview exercise for a backend developer with DDD and clean architecture experience. The full requirements came from a discussion about:

- System design (greenfield) + code review/refactor (brownfield) sessions
- Focus on BOM design change management (relevant to mold manufacturing domain)
- Progression from "Legacy Repository Layer with Mixed SQL & Logic" scenario
- Emphasis on identifying code smells and refactoring to clean architecture

## Contact / Questions

If you need to understand any design decisions or have questions about the requirements, refer to:
1. The database schema comments (business rules documented there)
2. The anti-pattern comments in `002_legacy_artifacts.sql`
3. This handoff document

---

**Created**: 2025-10-22
**Status**: Main branch legacy implementation ~50% complete
**Next Agent**: Pick up from "Fix .NET project structure" task above
