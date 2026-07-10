#!/bin/bash

BACKUP_FILE=$1

PGPASSWORD=postgres dropdb \
-h localhost \
-U postgres \
hotel_db

PGPASSWORD=postgres createdb \
-h localhost \
-U postgres \
hotel_db

PGPASSWORD=postgres psql \
-h localhost \
-U postgres \
-d hotel_db \
< "$BACKUP_FILE"

echo "Restore completed."