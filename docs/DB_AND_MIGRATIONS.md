# DB and Migrations

## Default strategy

- Use **SQLite** for local development.
- Use **D1** for Cloudflare deployment.
- Keep migrations in `services/shared/db/migrations`.

This keeps costs low and avoids DB container overhead.

## Why SQL-first over ORM-first

For a Python + JS hybrid monorepo, SQL-first migration files are the lowest-friction shared layer:

- no runtime lock-in to a single ORM ecosystem,
- no migration drift between languages,
- transparent schema diffs in PRs.

## Drizzle vs Python backend

Drizzle is excellent for TypeScript-heavy stacks. In this starter, backend ownership is FastAPI/Python, so canonical migrations are plain SQL.

Recommended compromise:

1. Keep canonical migrations SQL-first (already set).
2. Add Drizzle per-project when you need TS query ergonomics in frontend/server-side TS code.
3. Do not make Drizzle-generated SQL the only source unless TypeScript becomes the dominant DB runtime.

## Commands

```bash
# New migration file
pnpm db:new -- add_some_table

# Apply to local sqlite
pnpm db:migrate:local

# Apply to D1 local (wrangler preview DB)
pnpm db:migrate:d1:local

# Apply to D1 remote (Cloudflare account DB)
pnpm db:migrate:d1:remote
```

## Postgres path (optional)

If a future project truly needs Postgres semantics, keep the same SQL style where possible, and add a dedicated compatibility pass before production rollout.

Given free-tier constraints, prefer staying on SQLite/D1 unless you hit a hard requirement.
