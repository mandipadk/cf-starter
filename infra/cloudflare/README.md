# Cloudflare Infra

## One-command resource bootstrap

From repo root:

```bash
pnpm cf:bootstrap
```

This script:

1. Verifies `wrangler` auth.
2. Sets project-specific Worker names in both wrangler config files.
3. Creates and binds:
   - D1 database (`DB`)
   - KV namespace (`APP_KV`)
   - R2 bucket (`FILES`)
   - Queue (`JOBS_QUEUE`)
4. Applies remote D1 migrations.

Optional custom slug:

```bash
pnpm cf:bootstrap my-app
```

Explicit names:

```bash
pnpm cf:bootstrap -- \
  --slug my-app \
  --backend-name my-app-backend \
  --frontend-name my-app-frontend \
  --db-name my-app-d1 \
  --kv-name my-app-kv \
  --r2-name my-app-files \
  --queue-name my-app-jobs
```

Interactive:

```bash
pnpm cf:bootstrap -- --interactive
```

## Why this design

- No Terraform/Pulumi required for starter projects.
- Uses `wrangler ... --update-config` so IDs are patched directly into config.
- Keeps all infrastructure setup in reproducible scripts, not dashboard clicks.
