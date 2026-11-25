#!/usr/bin/env bash
set -euo pipefail

DB_NAME="${CARDPG_DB_NAME:-cardpg}"
DB_USER="${CARDPG_DB_USER:-cardpg}"
DB_PASS="${CARDPG_DB_PASS:-cardpg}"

sudo -u postgres psql -v ON_ERROR_STOP=1 \
  -v db_name="$DB_NAME" \
  -v db_user="$DB_USER" \
  -v db_pass="$DB_PASS" <<'SQL'
DROP DATABASE IF EXISTS :"db_name" WITH (FORCE);
DROP ROLE IF EXISTS :"db_user";
CREATE ROLE :"db_user" WITH LOGIN PASSWORD :'db_pass';
CREATE DATABASE :"db_name" OWNER :"db_user";
SQL

sudo -u postgres psql -v ON_ERROR_STOP=1 -d "$DB_NAME" \
  -v db_user="$DB_USER" <<'SQL'
GRANT ALL ON SCHEMA public TO :"db_user";
SQL

echo "Initialized PostgreSQL database '$DB_NAME' owned by role '$DB_USER'."
echo "Schema tables will be created automatically via beam-automigrate on server startup."
