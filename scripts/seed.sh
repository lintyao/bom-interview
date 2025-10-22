#!/bin/sh
# Seed the database with sample data

set -e

password="Interview@2024!"

echo "Seeding database..."

docker exec -i bom-interview-sql /opt/mssql-tools/bin/sqlcmd \
  -S localhost \
  -U sa \
  -P "$password" \
  -i /docker-entrypoint-initdb.d/003_seed.sql

echo "Database seeded successfully!"
