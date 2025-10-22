#!/bin/sh
# One-command setup: Start everything

set -e

script_dir="$(cd "$(dirname "$0")" && pwd)"
project_root="$(cd "$script_dir/.." && pwd)"

echo "=========================================="
echo "BOM Interview - Complete Setup"
echo "=========================================="
echo ""

# Start Docker containers
echo "1. Starting SQL Server container..."
cd "$project_root"
docker compose up -d

# Wait for SQL Server
echo ""
echo "2. Waiting for SQL Server to be ready..."
sh "$script_dir/wait-for-sql.sh"

# Run migrations
echo ""
echo "3. Running database migrations..."
sh "$script_dir/migrate.sh"

echo ""
echo "=========================================="
echo "Setup complete!"
echo "=========================================="
echo ""
echo "SQL Server is running on localhost:1433"
echo "  Database: BomInterview"
echo "  Username: sa"
echo "  Password: Interview@2024!"
echo ""
echo "To run the API:"
echo "  cd src/Bom.Api && dotnet run"
echo ""
echo "To run tests:"
echo "  cd src/Bom.Tests && dotnet test"
echo ""
echo "To reset the database:"
echo "  ./scripts/reset-db.sh"
echo ""
echo "To stop:"
echo "  docker compose down"
echo ""
