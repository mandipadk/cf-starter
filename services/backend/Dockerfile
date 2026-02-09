FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DATABASE_URL=sqlite:///./.data/app.db

WORKDIR /app

RUN pip install --no-cache-dir uv

COPY services/backend/pyproject.toml /app/services/backend/pyproject.toml
COPY services/backend/README.md /app/services/backend/README.md
COPY services/backend/src /app/services/backend/src
COPY services/shared/db/migrations /app/services/shared/db/migrations

WORKDIR /app/services/backend
RUN uv sync --no-dev

EXPOSE 8000

CMD ["sh", "-c", "uv run python -m app.migrate && uv run uvicorn app.main:app --host 0.0.0.0 --port 8000"]
