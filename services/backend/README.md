# Backend (FastAPI + Cloudflare Python Workers)

## Modes

1. **Local mode**: `uvicorn` + SQLite (`DATABASE_URL=sqlite:///...`).
2. **Edge mode**: `pywrangler dev` + Cloudflare bindings (D1/KV/R2/Queues).

## Commands

```bash
pnpm --filter @starter/backend dev
pnpm --filter @starter/backend dev:edge
pnpm --filter @starter/backend deploy
```

## Migrations

```bash
pnpm --filter @starter/backend db:migrate:local
pnpm --filter @starter/backend db:migrate:d1:local
pnpm --filter @starter/backend db:migrate:d1:remote
```

## Docker fallback

Build from repo root:

```bash
docker build -f services/backend/Dockerfile .
```

Run:

```bash
docker compose -f infra/docker/docker-compose.yml up --build
```
