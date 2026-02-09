#!/usr/bin/env bash
set -euo pipefail

DB_NAME="$(node -e 'const fs=require("fs");const cfg=JSON.parse(fs.readFileSync("wrangler.jsonc","utf8"));process.stdout.write((cfg.d1_databases?.[0]?.database_name)||"");')"

if [[ -z "${DB_NAME}" || "${DB_NAME}" == "replace-me-d1" ]]; then
  echo "D1 database name is not configured in services/backend/wrangler.jsonc"
  echo "Run: pnpm cf:bootstrap"
  exit 1
fi

pnpm exec wrangler d1 migrations apply "${DB_NAME}" --config wrangler.jsonc --remote
