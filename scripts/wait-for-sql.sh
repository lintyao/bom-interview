#!/bin/sh
# Wait for SQL Server to be ready

set -e

host="localhost"
port="1433"
password="Interview@2024!"
max_attempts=30
attempt=0

echo "Waiting for SQL Server to be ready..."

until docker exec bom-interview-sql /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "$password" -Q "SELECT 1" > /dev/null 2>&1
do
  attempt=$((attempt + 1))
  if [ $attempt -ge $max_attempts ]; then
    echo "SQL Server did not become ready in time"
    exit 1
  fi
  echo "SQL Server is unavailable - sleeping (attempt $attempt/$max_attempts)"
  sleep 2
done

echo "SQL Server is up and ready!"
