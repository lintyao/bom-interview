# BOM Design Change Management System

A system for managing Bill of Materials (BOM) changes in mold manufacturing with version control and audit trail capabilities.

## Overview

This project manages design changes for injection molds and their component parts. The system tracks:
- **Molds** - Manufacturing molds (e.g., "Injection Mold A")
- **Mold Parts** - Version-controlled components with specifications
- **Release Orders** - Audit trail for all BOM changes
- **Specifications** - Parsed dimensional data (box or cylinder parts)

## Domain Model

### Mold Parts (Version-Controlled)
Each part has:
- **MoldId** + **PartNo** - Composite business key
- **SystemVersion** - Auto-incrementing version number per part
- **CustomerVersion** - User-defined version label (e.g., "A", "B-1", "v2")
- **RawSpec** - Raw dimension string (e.g., "20*40.5*30" or "D20*40L")
- **Material** - Material type (e.g., "S136", "SKD61")
- **Quantity** - Number of parts needed
- **IsDeleted** - Soft delete flag

### Release Orders
All BOM changes flow through Release Orders with:
- **ReleaseReason** - NewRelease | FactoryDesignChange | CustomerDesignChange
- **ReleasedBy** - Email of person authorizing change
- **Items** - Collection of Create/Update/Delete actions

### Specifications
Parsed from RawSpec into:
- **IsCylinder** - Boolean (true if "D...L" format)
- **OrderedDimension** - Sorted dimensions (e.g., "20,30,40.5")

## Quick Start

### Prerequisites
- .NET 8 SDK
- Docker Desktop (or OrbStack)

### One-Command Setup

```bash
# Start database, run migrations, and seed data
./scripts/run-all.sh
```

This will:
1. Start SQL Server 2022 container
2. Wait for database readiness
3. Run schema migrations
4. Apply legacy artifacts (views, functions, stored procedures)
5. Seed sample data

### Run the API

```bash
cd src/Bom.Api
dotnet run
```

The API will be available at `http://localhost:5000`

### Run Tests

```bash
cd src/Bom.Tests
dotnet test
```

## API Endpoints

### Get Current Parts
```bash
GET /legacy/molds/{moldId}/parts/current
```

Example:
```bash
curl http://localhost:5000/legacy/molds/0/parts/current
```

### Apply Release Order
```bash
POST /legacy/release-orders/{id}/apply
```

Example:
```bash
curl -X POST http://localhost:5000/legacy/release-orders/0/apply
```

### Parse Specification
```bash
POST /legacy/spec/parse
Content-Type: application/json

{
  "raw": "D20*040L"
}
```

Example:
```bash
curl -X POST http://localhost:5000/legacy/spec/parse \
  -H "Content-Type: application/json" \
  -d '{"raw":"D20*040L"}'
```

### Quick Bump Version
```bash
POST /legacy/quick-bump
Content-Type: application/json

{
  "moldId": 0,
  "partNo": "P-001"
}
```

Example:
```bash
curl -X POST http://localhost:5000/legacy/quick-bump \
  -H "Content-Type: application/json" \
  -d '{"moldId":0,"partNo":"P-001"}'
```

## Database Connection

- **Host**: localhost:1433
- **Database**: BomInterview
- **Username**: sa
- **Password**: Interview@2024!

## Sample Data

The seed script creates:
- 1 Mold: "Injection Mold A" (ID=0)
- 3 Parts:
  - P-001: Core Block (2 versions)
  - P-002: Ejector Pin
  - P-003: Cavity Insert
- 2 Release Orders demonstrating the audit trail

## Project Structure

```
bom-interview/
├── db/
│   ├── init/
│   │   ├── 001_schema.sql           # Core tables
│   │   ├── 002_legacy_artifacts.sql # Views, functions, sprocs
│   │   └── 003_seed.sql             # Sample data
│   └── teardown/
│       └── drop_all.sql             # Database cleanup
├── scripts/
│   ├── wait-for-sql.sh              # Wait for SQL Server
│   ├── migrate.sh                   # Run migrations
│   ├── seed.sh                      # Load seed data
│   ├── reset-db.sh                  # Reset database
│   └── run-all.sh                   # Complete setup
├── src/
│   ├── Bom.Data/                    # Data access layer
│   ├── Bom.Api/                     # Web API
│   └── Bom.Tests/                   # Tests
└── docker-compose.yml
```

## Business Rules

1. **All BOM changes go through ReleaseOrders** - No direct part modifications
2. **SystemVersion auto-increments** - Managed by system per (MoldId, PartNo)
3. **CustomerVersion is user-controlled** - Freeform text for customer communication
4. **Updates create new rows** - Append-only for version history
5. **Deletes are soft** - Set IsDeleted=1, preserve history
6. **Specs are parsed consistently** - Box: "20*30*40" → [20,30,40], Cylinder: "D20*40L" → [20,40]

## Tech Stack

- **.NET 8** - Framework
- **Dapper** - Micro-ORM for data access
- **SQL Server 2022** - Database (Docker)
- **xUnit** - Testing framework
- **Minimal APIs** - Lightweight web framework

## Useful Commands

### Database Management
```bash
# Reset database (teardown + migrate + seed)
./scripts/reset-db.sh

# View database logs
docker logs bom-interview-sql

# Stop database
docker compose down

# Remove all data volumes
docker compose down -v
```

### Development
```bash
# Build all projects
dotnet build

# Run tests with details
dotnet test --verbosity normal

# Watch mode for API
cd src/Bom.Api
dotnet watch run
```

## Notes

- The `/legacy` endpoint prefix indicates this is legacy code
- Database initialization scripts are in `db/init/` and run in order
- SQL Server runs in Docker on port 1433
- The API uses connection string from `appsettings.json`
