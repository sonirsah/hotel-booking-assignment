#!/usr/bin/env bash
# Restore a dump created by backup.sh (.sql.gz or plain .sql).
#
# WARNING: the target database is dropped and recreated first.
#
# Usage: scripts/restore.sh [--yes] <backup-file>
set -euo pipefail

export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"
export PGDATABASE="${PGDATABASE:-hotel_db}"

assume_yes=false
if [[ "${1:-}" == "--yes" ]]; then
  assume_yes=true
  shift
fi

backup_file="${1:-}"

if [[ -z "${backup_file}" ]]; then
  echo "Usage: $0 [--yes] <backup-file>" >&2
  exit 1
fi

if [[ ! -f "${backup_file}" ]]; then
  echo "Backup file not found: ${backup_file}" >&2
  exit 1
fi

if [[ "${assume_yes}" != true ]]; then
  read -r -p "This will DROP and recreate '${PGDATABASE}' on ${PGHOST}:${PGPORT}. Continue? [y/N] " answer
  if [[ ! "${answer}" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi
fi

psql -v ON_ERROR_STOP=1 -d postgres -c "DROP DATABASE IF EXISTS \"${PGDATABASE}\" WITH (FORCE)"
psql -v ON_ERROR_STOP=1 -d postgres -c "CREATE DATABASE \"${PGDATABASE}\""

if [[ "${backup_file}" == *.gz ]]; then
  gunzip -c "${backup_file}" | psql -v ON_ERROR_STOP=1 -d "${PGDATABASE}" -q
else
  psql -v ON_ERROR_STOP=1 -d "${PGDATABASE}" -q < "${backup_file}"
fi

echo "Restore completed from ${backup_file}"
