# Architecture

## Core decisions

1. **Cloudflare-first runtime**
   - Frontend deploys with OpenNext on Workers.
   - Backend deploys as Python Worker with FastAPI ASGI adapter.
2. **Containerless local-first**
   - Local backend uses SQLite + uvicorn.
   - No local Redis/Postgres containers required.
3. **SQL-first migrations**
   - Shared SQL files are the source of truth.
   - Used by local SQLite and D1.

## Service boundaries

- `services/frontend`: UI, DX-focused local dev, edge deploy target.
- `services/backend`: API, cache/queue/storage bindings, lightweight data layer.
- `services/shared/db`: schema evolution via SQL migrations.

## Data and platform mapping

- **Primary DB**: SQLite local, D1 in Cloudflare.
- **Object storage**: R2 (`FILES` binding).
- **Cache/session/flags**: KV (`APP_KV` binding).
- **Async jobs**: Queues (`JOBS_QUEUE` producer binding).

## Suggested additions for your starter

1. `services/shared/contracts` for OpenAPI/JSON schema contracts shared by frontend/backend.
2. GitHub Actions for lint + tests + deploy previews.
3. Feature flag helper using KV with local file fallback.
4. Simple audit log table and `/api/audit` endpoint pattern for future projects.
5. `docs/decisions/` ADR folder to capture architecture tradeoffs per project clone.
