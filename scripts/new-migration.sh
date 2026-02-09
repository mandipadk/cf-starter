#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash scripts/new-migration.sh <migration_name>"
  exit 1
fi

NAME="$1"
TARGET_DIR="services/shared/db/migrations"

LAST="$(
  ls -1 "${TARGET_DIR}" 2>/dev/null \
    | sed -n 's/^\([0-9][0-9][0-9][0-9]\)_.*/\1/p' \
    | sort \
    | tail -1
)"
if [[ -z "${LAST}" ]]; then
  NEXT="0001"
else
  NEXT="$(printf "%04d" $((10#${LAST} + 1)))"
fi

FILE="${TARGET_DIR}/${NEXT}_${NAME}.sql"

cat > "${FILE}" <<'SQL'
-- Write forward-only SQL migration statements here.
SQL

echo "Created migration: ${FILE}"
