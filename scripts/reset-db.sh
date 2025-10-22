#!/bin/sh
# Reset database to clean state

set -e

script_dir="$(cd "$(dirname "$0")" && pwd)"

echo "Resetting database..."

# Run teardown
password="Interview@2024!"
docker exec -i bom-interview-sql /opt/mssql-tools/bin/sqlcmd \
  -S localhost \
  -U sa \
  -P "$password" \
  < "$script_dir/../db/teardown/drop_all.sql"

# Run migrations
sh "$script_dir/migrate.sh"

# Run seed
sh "$script_dir/seed.sh"

echo "Database reset completed!"
