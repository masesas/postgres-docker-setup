#!/bin/bash
set -e

#######################################
# Function: split string by semicolon
# Usage   : split_string "db1;db2;db3"
#######################################
split_string() {
  local input="$1"
  IFS=';' read -ra DB_ARRAY <<< "$input"
  echo "${DB_ARRAY[@]}"
}

#######################################
# Function: create database if not exists
#######################################
create_database_if_not_exists() {
  local db_name="$1"

  echo "🔍 Checking database: $db_name"

  psql -v ON_ERROR_STOP=1 \
       --username "$POSTGRES_USER" \
       --dbname "$POSTGRES_DB" <<-EOSQL
    SELECT 'CREATE DATABASE "$db_name"'
    WHERE NOT EXISTS (
      SELECT FROM pg_database WHERE datname = '$db_name'
    )\\gexec
EOSQL

  echo "✅ Database ready: $db_name"
}

#######################################
# Function: run all migrations
#######################################
run_migrations() {
  local db_name="$1"

  echo "🚀 Running migrations for database: $db_name"

  for file in /migrations/*.sql; do
    if [ -f "$file" ]; then
      echo "📄 Executing: $file"
      psql -v ON_ERROR_STOP=1 \
           --username "$POSTGRES_USER" \
           --dbname "$db_name" \
           -f "$file"
    fi
  done

  echo "🎉 Migrations completed for: $db_name"
}

#######################################
# Main Execution
#######################################
if [ -z "$LIST_DB" ]; then
  echo "❌ LIST_DB is not defined"
  exit 1
fi

DATABASES=$(split_string "$LIST_DB")

for db in $DATABASES; do
  create_database_if_not_exists "$db"
  run_migrations "$db"
done

echo "✅ All databases initialized successfully"
