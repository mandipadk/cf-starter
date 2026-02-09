#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash scripts/configure-preview-workers.sh <suffix>"
  echo "Example: bash scripts/configure-preview-workers.sh pr-42"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

SUFFIX="$1"
BASE_SLUG="${PROJECT_SLUG:-$(basename "${ROOT_DIR}" | tr '[:upper:]' '[:lower:]' | tr '_ ' '--')}"
PREVIEW_SLUG="${BASE_SLUG}-${SUFFIX}"
BACKEND_NAME="${PREVIEW_SLUG}-backend"
FRONTEND_NAME="${PREVIEW_SLUG}-frontend"

node infra/cloudflare/apply-project-names.mjs \
  --slug "${PREVIEW_SLUG}" \
  --backend-name "${BACKEND_NAME}" \
  --frontend-name "${FRONTEND_NAME}"

echo "Preview workers configured:"
echo "- backend:  ${BACKEND_NAME}"
echo "- frontend: ${FRONTEND_NAME}"
