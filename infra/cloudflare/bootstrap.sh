#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  bash infra/cloudflare/bootstrap.sh [slug]
  bash infra/cloudflare/bootstrap.sh --slug <slug> [options]

Options:
  --slug <slug>                  Project slug base for default names
  --backend-name <name>          Backend Worker name
  --frontend-name <name>         Frontend Worker name
  --db-name <name>               D1 database name
  --kv-name <name>               KV namespace name
  --r2-name <name>               R2 bucket name
  --queue-name <name>            Queue name
  --interactive, -i              Prompt for values with defaults
  --help, -h                     Show this help

Env overrides:
  PROJECT_SLUG / CF_SLUG
  CF_BACKEND_NAME
  CF_FRONTEND_NAME
  CF_D1_NAME
  CF_KV_NAME
  CF_R2_NAME
  CF_QUEUE_NAME

Examples:
  pnpm cf:bootstrap
  pnpm cf:bootstrap -- --slug my-app
  pnpm cf:bootstrap -- --slug my-app --db-name my-db --kv-name my-kv
  pnpm cf:bootstrap -- --interactive
EOF
}

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${ROOT_DIR}"

BACKEND_CONFIG="services/backend/wrangler.jsonc"

POSITIONAL_SLUG=""
ARG_SLUG=""
ARG_BACKEND_NAME=""
ARG_FRONTEND_NAME=""
ARG_DB_NAME=""
ARG_KV_NAME=""
ARG_R2_NAME=""
ARG_QUEUE_NAME=""
INTERACTIVE="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --slug)
      ARG_SLUG="$2"
      shift 2
      ;;
    --backend-name)
      ARG_BACKEND_NAME="$2"
      shift 2
      ;;
    --frontend-name)
      ARG_FRONTEND_NAME="$2"
      shift 2
      ;;
    --db-name)
      ARG_DB_NAME="$2"
      shift 2
      ;;
    --kv-name)
      ARG_KV_NAME="$2"
      shift 2
      ;;
    --r2-name)
      ARG_R2_NAME="$2"
      shift 2
      ;;
    --queue-name)
      ARG_QUEUE_NAME="$2"
      shift 2
      ;;
    --interactive|-i)
      INTERACTIVE="true"
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      if [[ -z "${POSITIONAL_SLUG}" ]]; then
        POSITIONAL_SLUG="$1"
        shift
      else
        echo "Unexpected argument: $1"
        usage
        exit 1
      fi
      ;;
  esac
done

PROJECT_SLUG="${ARG_SLUG:-${PROJECT_SLUG:-${CF_SLUG:-${POSITIONAL_SLUG:-$(basename "${ROOT_DIR}" | tr '[:upper:]' '[:lower:]' | tr '_ ' '--')}}}}"
BACKEND_WORKER_NAME="${ARG_BACKEND_NAME:-${CF_BACKEND_NAME:-${PROJECT_SLUG}-backend}}"
FRONTEND_WORKER_NAME="${ARG_FRONTEND_NAME:-${CF_FRONTEND_NAME:-${PROJECT_SLUG}-frontend}}"
DB_NAME="${ARG_DB_NAME:-${CF_D1_NAME:-${PROJECT_SLUG}-d1}}"
KV_NAME="${ARG_KV_NAME:-${CF_KV_NAME:-${PROJECT_SLUG}-kv}}"
R2_NAME="${ARG_R2_NAME:-${CF_R2_NAME:-${PROJECT_SLUG}-files}}"
QUEUE_NAME="${ARG_QUEUE_NAME:-${CF_QUEUE_NAME:-${PROJECT_SLUG}-jobs}}"

if [[ "${INTERACTIVE}" == "true" ]]; then
  read -r -p "Project slug [${PROJECT_SLUG}]: " INPUT
  PROJECT_SLUG="${INPUT:-${PROJECT_SLUG}}"

  read -r -p "Backend worker name [${BACKEND_WORKER_NAME}]: " INPUT
  BACKEND_WORKER_NAME="${INPUT:-${BACKEND_WORKER_NAME}}"

  read -r -p "Frontend worker name [${FRONTEND_WORKER_NAME}]: " INPUT
  FRONTEND_WORKER_NAME="${INPUT:-${FRONTEND_WORKER_NAME}}"

  read -r -p "D1 database name [${DB_NAME}]: " INPUT
  DB_NAME="${INPUT:-${DB_NAME}}"

  read -r -p "KV namespace name [${KV_NAME}]: " INPUT
  KV_NAME="${INPUT:-${KV_NAME}}"

  read -r -p "R2 bucket name [${R2_NAME}]: " INPUT
  R2_NAME="${INPUT:-${R2_NAME}}"

  read -r -p "Queue name [${QUEUE_NAME}]: " INPUT
  QUEUE_NAME="${INPUT:-${QUEUE_NAME}}"
fi

echo "==> Cloudflare bootstrap configuration"
echo "    slug:           ${PROJECT_SLUG}"
echo "    backend worker: ${BACKEND_WORKER_NAME}"
echo "    frontend worker: ${FRONTEND_WORKER_NAME}"
echo "    d1:             ${DB_NAME}"
echo "    kv:             ${KV_NAME}"
echo "    r2:             ${R2_NAME}"
echo "    queue:          ${QUEUE_NAME}"

echo "==> Verifying Cloudflare auth"
pnpm exec wrangler whoami >/dev/null

echo "==> Normalizing backend wrangler config"
node infra/cloudflare/normalize-backend-config.mjs normalize

echo "==> Syncing Worker names into wrangler configs"
node infra/cloudflare/apply-project-names.mjs \
  --slug "${PROJECT_SLUG}" \
  --backend-name "${BACKEND_WORKER_NAME}" \
  --frontend-name "${FRONTEND_WORKER_NAME}"

D1_ID="$(node infra/cloudflare/normalize-backend-config.mjs get d1_id)"
KV_ID="$(node infra/cloudflare/normalize-backend-config.mjs get kv_id)"
R2_BUCKET="$(node infra/cloudflare/normalize-backend-config.mjs get r2_name)"
CURRENT_QUEUE="$(node infra/cloudflare/normalize-backend-config.mjs get queue_name)"

if [[ "${D1_ID}" == "replace-me-d1-id" || -z "${D1_ID}" ]]; then
  echo "==> Creating D1 database (${DB_NAME}) and patching wrangler config"
  pnpm exec wrangler d1 create "${DB_NAME}" --config "${BACKEND_CONFIG}" --binding DB --update-config
  node infra/cloudflare/normalize-backend-config.mjs normalize
else
  echo "==> D1 already configured (${D1_ID})"
fi

if [[ "${KV_ID}" == "replace-me-kv-id" || -z "${KV_ID}" ]]; then
  echo "==> Creating KV namespace (${KV_NAME}) and patching wrangler config"
  pnpm exec wrangler kv namespace create "${KV_NAME}" --config "${BACKEND_CONFIG}" --binding APP_KV --update-config
  node infra/cloudflare/normalize-backend-config.mjs normalize
else
  echo "==> KV already configured (${KV_ID})"
fi

if [[ "${R2_BUCKET}" == "replace-me-r2-bucket" || -z "${R2_BUCKET}" ]]; then
  TARGET_R2_BUCKET="${R2_NAME}"
else
  TARGET_R2_BUCKET="${R2_BUCKET}"
fi

if NO_COLOR=1 pnpm exec wrangler r2 bucket list | awk -F': +' '/^name:/{print $2}' | grep -Fxq "${TARGET_R2_BUCKET}"; then
  echo "==> R2 bucket exists (${TARGET_R2_BUCKET})"
else
  echo "==> Creating R2 bucket (${TARGET_R2_BUCKET})"
  if ! pnpm exec wrangler r2 bucket create "${TARGET_R2_BUCKET}"; then
    if NO_COLOR=1 pnpm exec wrangler r2 bucket list | awk -F': +' '/^name:/{print $2}' | grep -Fxq "${TARGET_R2_BUCKET}"; then
      echo "==> R2 bucket already exists (${TARGET_R2_BUCKET})"
    else
      echo "Failed to create R2 bucket: ${TARGET_R2_BUCKET}"
      exit 1
    fi
  fi
fi
node infra/cloudflare/set-r2-name.mjs "${BACKEND_CONFIG}" "${TARGET_R2_BUCKET}"
node infra/cloudflare/normalize-backend-config.mjs normalize

if [[ "${CURRENT_QUEUE}" == "replace-me-queue" || -z "${CURRENT_QUEUE}" ]]; then
  TARGET_QUEUE_NAME="${QUEUE_NAME}"
else
  TARGET_QUEUE_NAME="${CURRENT_QUEUE}"
fi

if NO_COLOR=1 pnpm exec wrangler queues list | grep -Fq "${TARGET_QUEUE_NAME}"; then
  echo "==> Queue exists (${TARGET_QUEUE_NAME})"
else
  echo "==> Creating Queue (${TARGET_QUEUE_NAME})"
  if ! pnpm exec wrangler queues create "${TARGET_QUEUE_NAME}" --message-retention-period-secs 86400; then
    if NO_COLOR=1 pnpm exec wrangler queues list | grep -Fq "${TARGET_QUEUE_NAME}"; then
      echo "==> Queue already exists (${TARGET_QUEUE_NAME})"
    else
      echo "Failed to create Queue: ${TARGET_QUEUE_NAME}"
      exit 1
    fi
  fi
fi
node infra/cloudflare/set-queue-name.mjs "${BACKEND_CONFIG}" "${TARGET_QUEUE_NAME}"
node infra/cloudflare/normalize-backend-config.mjs normalize

echo "==> Applying remote D1 migrations"
pnpm --filter @starter/backend db:migrate:d1:remote

echo
echo "Bootstrap complete."
echo "Next:"
echo "1) Add secrets: pnpm exec wrangler secret put <KEY> --config services/backend/wrangler.jsonc"
echo "2) Deploy backend: pnpm --filter @starter/backend deploy"
echo "3) Deploy frontend: pnpm --filter @starter/frontend deploy"
