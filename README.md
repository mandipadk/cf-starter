# Starter Default (JS + Python Monorepo)

Cloudflare-first starter repo for personal projects:

- **Frontend**: Next.js (OpenNext adapter for Workers)
- **Backend**: FastAPI (local uvicorn + Cloudflare Python Workers)
- **DB**: SQLite local, D1 on Cloudflare
- **Storage/Cache/Async**: R2 + KV + Queues

## Monorepo layout

```txt
docs/
infra/
  cloudflare/
  docker/
services/
  frontend/
  backend/
  shared/
    db/
scripts/
```

## Local setup (no containers)

```bash
pnpm setup:local
pnpm dev
```

Frontend: `http://localhost:3000`
Backend: `http://localhost:8000`

## Cloudflare bootstrap

```bash
pnpm cf:whoami
pnpm cf:bootstrap
```

This provisions D1/KV/R2/Queue, patches wrangler config, and applies D1 migrations.

Custom naming (optional):

```bash
pnpm cf:bootstrap -- \
  --slug my-app \
  --db-name my-app-d1 \
  --kv-name my-app-kv \
  --r2-name my-app-files \
  --queue-name my-app-jobs
```

Interactive mode:

```bash
pnpm cf:bootstrap -- --interactive
```

## Deploy

```bash
pnpm --filter @starter/backend deploy
pnpm --filter @starter/frontend deploy
```

## Database workflow

- Add migration: `pnpm db:new -- add_some_table`
- Apply local SQLite migrations: `pnpm db:migrate:local`
- Apply D1 local preview migrations: `pnpm db:migrate:d1:local`
- Apply D1 remote migrations: `pnpm db:migrate:d1:remote`

See:

- `docs/DB_AND_MIGRATIONS.md`
- `docs/FREE_TIER_PLAYBOOK.md`
- `docs/ARCHITECTURE.md`

## GitHub Actions

- `CI`: lint + typecheck + test on PRs/push.
- `Deploy Preview`: deploys PR-specific backend/frontend Workers.

Required repository secret for preview deploy:

- `CLOUDFLARE_API_TOKEN`
