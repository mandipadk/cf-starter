from __future__ import annotations

import asyncio
from pathlib import Path

import aiosqlite

from app.db import database_url, sqlite_path_from_url

MIGRATIONS_TABLE = "_schema_migrations"


def migrations_dir() -> Path:
    services_dir = Path(__file__).resolve().parents[3]
    return services_dir / "shared" / "db" / "migrations"


def migration_files() -> list[Path]:
    directory = migrations_dir()
    if not directory.exists():
        raise RuntimeError(f"Migration directory does not exist: {directory}")
    return sorted(directory.glob("*.sql"))


async def apply_migrations() -> list[str]:
    url = database_url()
    db_path = sqlite_path_from_url(url)
    db_path.parent.mkdir(parents=True, exist_ok=True)

    applied_now: list[str] = []
    async with aiosqlite.connect(db_path.as_posix()) as conn:
        await conn.execute(
            f"""
            CREATE TABLE IF NOT EXISTS {MIGRATIONS_TABLE} (
              filename TEXT PRIMARY KEY,
              applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        cursor = await conn.execute(f"SELECT filename FROM {MIGRATIONS_TABLE}")
        already_applied = {row[0] for row in await cursor.fetchall()}

        for migration in migration_files():
            if migration.name in already_applied:
                continue
            await conn.executescript(migration.read_text(encoding="utf-8"))
            await conn.execute(
                f"INSERT INTO {MIGRATIONS_TABLE} (filename) VALUES (?)",
                (migration.name,),
            )
            applied_now.append(migration.name)

        await conn.commit()

    return applied_now


async def main() -> None:
    applied = await apply_migrations()
    if not applied:
        print("No pending migrations.")
        return
    print("Applied migrations:")
    for item in applied:
        print(f"- {item}")


if __name__ == "__main__":
    asyncio.run(main())
