#!/bin/sh
# Run database migrations

set -e

password="Interview@2024!"
script_dir="$(cd "$(dirname "$0")" && pwd)"
db_dir="$(cd "$script_dir/../db/init" && pwd)"

echo "Running database migrations..."

# Run each migration script in order
for script in "$db_dir"/*.sql; do
  echo "Executing $(basename "$script")..."
  docker exec -i bom-interview-sql /opt/mssql-tools/bin/sqlcmd \
    -S localhost \
    -U sa \
    -P "$password" \
    -i "/docker-entrypoint-initdb.d/$(basename "$script")"
done

echo "Migrations completed successfully!"
