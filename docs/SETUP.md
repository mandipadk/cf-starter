# Setup

## Prerequisites

- Node.js 20+
- pnpm
- Python 3.12+
- uv
- Cloudflare account + Wrangler auth (`wrangler login`)

## Local dev setup

```bash
pnpm setup:local
pnpm dev
```

## Cloudflare setup

```bash
pnpm cf:whoami
pnpm cf:bootstrap
```

Optional custom names:

```bash
pnpm cf:bootstrap -- --slug my-app --db-name my-app-d1 --kv-name my-app-kv --r2-name my-app-files --queue-name my-app-jobs
```

## Common commands

```bash
pnpm lint
pnpm test
pnpm build

pnpm --filter @starter/backend dev
pnpm --filter @starter/backend dev:edge
pnpm --filter @starter/frontend dev
pnpm --filter @starter/frontend preview
```

## GitHub Actions setup

For preview deploy workflow, add repository secret:

- `CLOUDFLARE_API_TOKEN`
