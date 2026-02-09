# Shared DB

This folder is the canonical source of database schema changes for the monorepo.

## Why SQL-first

- It keeps Python and JavaScript services aligned without coupling to one ORM runtime.
- It avoids ORM lock-in and keeps migration output fully transparent.
- The same migration files are used by local SQLite and Cloudflare D1.

## Workflow

1. Add a new SQL file in `migrations/` with an increasing prefix (`0002_...sql`).
2. Apply locally with:
   - `pnpm db:migrate:local`
3. Apply to D1:
   - `pnpm db:migrate:d1:local` (local D1 for Worker preview)
   - `pnpm db:migrate:d1:remote` (Cloudflare remote D1)

## Optional Drizzle

If a future project needs type-safe query building in TypeScript, add Drizzle in the consuming service while keeping this SQL migration directory as the source of truth.
