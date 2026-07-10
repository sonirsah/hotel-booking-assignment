#!/bin/bash

TIMESTAMP=$(date +%Y%m%d_%H%M%S)

mkdir -p backups

PGPASSWORD=postgres pg_dump \
-h localhost \
-U postgres \
-d hotel_db \
> backups/hotel_db_${TIMESTAMP}.sql

echo "Backup saved."