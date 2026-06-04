#!/bin/bash

# Load environment variables
if [ -f .env ]; then
  export $(cat .env | xargs)
fi

DB_USER=${POSTGRES_USER:-postgres}
DB_HOST="localhost"
DB_PORT=${POSTGRES_PORT:-5432}

function show_help() {
  echo "Usage: ./manage-db.sh [command] [database_name] [username] [password]"
  echo ""
  echo "Commands:"
  echo "  create  - Membuat database dan user baru"
  echo "  drop    - Menghapus database dan user"
  echo ""
  echo "Example:"
  echo "  ./manage-db.sh create myapp_db myapp_user myapp_pass"
  echo "  ./manage-db.sh drop myapp_db myapp_user"
}

if [ "$#" -lt 2 ]; then
  show_help
  exit 1
fi

COMMAND=$1
NEW_DB=$2
NEW_USER=$3
NEW_PASS=$4

case $COMMAND in
  create)
    if [ -z "$NEW_USER" ] || [ -z "$NEW_PASS" ]; then
      echo "Error: Butuh username dan password untuk create."
      show_help
      exit 1
    fi
    echo "Creating database '$NEW_DB' and user '$NEW_USER'..."
    docker exec -it shared-postgres-db psql -U $DB_USER -c "CREATE USER $NEW_USER WITH PASSWORD '$NEW_PASS';"
    docker exec -it shared-postgres-db psql -U $DB_USER -c "CREATE DATABASE $NEW_DB OWNER $NEW_USER;"
    docker exec -it shared-postgres-db psql -U $DB_USER -c "GRANT ALL PRIVILEGES ON DATABASE $NEW_DB TO $NEW_USER;"
    echo "✅ Database and user created successfully."
    ;;

  drop)
    echo "Dropping database '$NEW_DB'..."
    # Force disconnect users and drop db
    docker exec -it shared-postgres-db psql -U $DB_USER -c "SELECT pg_terminate_backend(pg_stat_activity.pid) FROM pg_stat_activity WHERE pg_stat_activity.datname = '$NEW_DB' AND pid <> pg_backend_pid();"
    docker exec -it shared-postgres-db psql -U $DB_USER -c "DROP DATABASE IF EXISTS $NEW_DB;"

    if [ ! -z "$NEW_USER" ]; then
      echo "Dropping user '$NEW_USER'..."
      docker exec -it shared-postgres-db psql -U $DB_USER -c "DROP USER IF EXISTS $NEW_USER;"
    fi
    echo "✅ Database (and user if provided) dropped successfully."
    ;;

  *)
    show_help
    exit 1
    ;;
esac
