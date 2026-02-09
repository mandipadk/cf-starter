# Free Tier Playbook

## Cost-aware defaults in this repo

- **Frontend hosting**: Workers via OpenNext (or Vercel fallback if needed).
- **API hosting**: Python Worker (FastAPI ASGI).
- **DB**: D1 (prod), SQLite (local).
- **Storage**: R2.
- **Redis alternatives**: KV + Queues (+ Durable Objects if needed later).

## Redis replacement patterns

1. **KV as cache + config store**
   - user session snapshots
   - feature flags
   - precomputed API responses
2. **Queues as async pipeline**
   - enqueue email/webhook/image tasks
   - worker route responds quickly, long work happens async
3. **Durable Objects for lock/stateful coordination**
   - per-user rate limiter
   - chat/game room state
   - lightweight mutex

## Practical low-cost architecture

1. API writes to D1 quickly.
2. Expensive side effects go to Queue.
3. Worker consumers perform external calls and write result to D1/R2.
4. Frequently read data is mirrored in KV with TTL.

## Build/deploy hygiene to avoid surprise costs

1. Enable branch filters for deploys (only main + selected preview branches).
2. Keep image/video processing async and batched.
3. Add basic request/rate guards early.
4. Set budget alarms and usage checks monthly.
