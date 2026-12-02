#!/usr/bin/env bash
# Dump the database to a compressed file, optionally upload it to S3 and
# remove local backups older than BACKUP_RETENTION_DAYS.
#
# Connection settings use the standard libpq variables and default to the
# local docker compose database. Optional settings:
#   BACKUP_DIR             where dumps are written        (default: backups)
#   BACKUP_S3_BUCKET       upload each dump to this bucket (default: disabled)
#   BACKUP_RETENTION_DAYS  local retention in days         (default: 7)
set -euo pipefail

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"
export PGDATABASE="${PGDATABASE:-hotel_db}"

BACKUP_DIR="${BACKUP_DIR:-backups}"
BACKUP_RETENTION_DAYS="${BACKUP_RETENTION_DAYS:-7}"

timestamp="$(date +%Y%m%d_%H%M%S)"
file="${BACKUP_DIR}/${PGDATABASE}_${timestamp}.sql.gz"

mkdir -p "${BACKUP_DIR}"

pg_dump --no-owner | gzip > "${file}"
echo "Backup saved: ${file}"

if [[ -n "${BACKUP_S3_BUCKET:-}" ]]; then
  aws s3 cp "${file}" "s3://${BACKUP_S3_BUCKET}/$(basename "${file}")" --sse AES256
  echo "Uploaded to s3://${BACKUP_S3_BUCKET}/"
fi

find "${BACKUP_DIR}" -name "${PGDATABASE}_*.sql.gz" -type f -mtime "+${BACKUP_RETENTION_DAYS}" -delete
