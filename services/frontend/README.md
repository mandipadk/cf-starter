# Frontend (Next.js on Cloudflare Workers)

This app uses the OpenNext Cloudflare adapter.

## Commands

```bash
pnpm --filter @starter/frontend dev
pnpm --filter @starter/frontend preview
pnpm --filter @starter/frontend deploy
```

## Environment

- `NEXT_PUBLIC_API_BASE_URL` points to backend base URL.
- In local dev, default is `http://localhost:8000`.

## Notes

- `dev` runs Next.js dev server.
- `preview` runs workerd-compatible preview via OpenNext.
