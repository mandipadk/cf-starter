# Docker Fallback

This starter is designed to run without Docker containers by default.

If you need parity checks or a single-container backend deployment path:

```bash
docker compose -f infra/docker/docker-compose.yml up --build
```

Notes:

- This only runs the backend container.
- The backend uses SQLite in a named Docker volume.
- No extra service containers are required.
