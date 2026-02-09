from __future__ import annotations

import os
from pathlib import Path
from typing import Any, Iterable

import aiosqlite
from fastapi import Request

DEFAULT_DATABASE_URL = "sqlite:///./.data/app.db"


def database_url() -> str:
    return os.getenv("DATABASE_URL", DEFAULT_DATABASE_URL)


def sqlite_path_from_url(url: str) -> Path:
    if not url.startswith("sqlite:///"):
        raise RuntimeError(
            "Only sqlite is enabled by default. Set DATABASE_URL=sqlite:///... for local development."
        )
    raw = url.removeprefix("sqlite:///")
    return Path(raw).expanduser()


def has_d1_binding(request: Request) -> bool:
    env = request.scope.get("env")
    return bool(env and hasattr(env, "DB"))


def _normalize_rows(rows: Any) -> list[dict[str, Any]]:
    normalized: list[dict[str, Any]] = []
    for row in rows:
        try:
            normalized.append(dict(row))
            continue
        except Exception:
            pass
        if hasattr(row, "to_py"):
            maybe_dict = row.to_py()
            if isinstance(maybe_dict, dict):
                normalized.append(maybe_dict)
                continue
        normalized.append({"value": row})
    return normalized


async def _d1_fetch_all(request: Request, query: str, params: Iterable[Any]) -> list[dict[str, Any]]:
    stmt = request.scope["env"].DB.prepare(query)
    if params:
        stmt = stmt.bind(*params)
    result = await stmt.all()
    return _normalize_rows(result.results)


async def _d1_execute(request: Request, query: str, params: Iterable[Any]) -> None:
    stmt = request.scope["env"].DB.prepare(query)
    if params:
        stmt = stmt.bind(*params)
    await stmt.run()


async def _sqlite_fetch_all(query: str, params: Iterable[Any]) -> list[dict[str, Any]]:
    db_path = sqlite_path_from_url(database_url())
    db_path.parent.mkdir(parents=True, exist_ok=True)
    async with aiosqlite.connect(db_path.as_posix()) as conn:
        conn.row_factory = aiosqlite.Row
        cursor = await conn.execute(query, tuple(params))
        rows = await cursor.fetchall()
        return [dict(row) for row in rows]


async def _sqlite_execute(query: str, params: Iterable[Any]) -> None:
    db_path = sqlite_path_from_url(database_url())
    db_path.parent.mkdir(parents=True, exist_ok=True)
    async with aiosqlite.connect(db_path.as_posix()) as conn:
        await conn.execute(query, tuple(params))
        await conn.commit()


async def fetch_all(request: Request, query: str, params: Iterable[Any] = ()) -> list[dict[str, Any]]:
    if has_d1_binding(request):
        return await _d1_fetch_all(request, query, params)
    return await _sqlite_fetch_all(query, params)


async def execute(request: Request, query: str, params: Iterable[Any] = ()) -> None:
    if has_d1_binding(request):
        await _d1_execute(request, query, params)
        return
    await _sqlite_execute(query, params)
