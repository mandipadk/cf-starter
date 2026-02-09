from __future__ import annotations

import json
import os
from datetime import datetime, timezone
from uuid import uuid4

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from app.db import execute, fetch_all, has_d1_binding

app = FastAPI(title="Starter Backend", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[os.getenv("FRONTEND_ORIGIN", "http://localhost:3000")],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class TodoCreate(BaseModel):
    title: str = Field(min_length=1, max_length=160)


class TodoUpdate(BaseModel):
    is_done: bool


class CacheWrite(BaseModel):
    value: str
    ttl_seconds: int | None = Field(default=300, ge=60, le=86400)


class JobRequest(BaseModel):
    kind: str = Field(min_length=1, max_length=64)
    payload: dict


@app.get("/")
async def root() -> dict[str, str]:
    return {"message": "Starter backend is running. Hit /health and /api/todos."}


@app.get("/health")
async def health(request: Request) -> dict[str, str | bool]:
    runtime = "cloudflare-python-worker" if has_d1_binding(request) else "local-uvicorn"
    return {"ok": True, "runtime": runtime}


@app.get("/api/todos")
async def list_todos(request: Request) -> dict[str, list[dict]]:
    rows = await fetch_all(
        request,
        "SELECT id, title, is_done, created_at FROM todos ORDER BY created_at DESC",
    )
    return {"items": rows}


@app.post("/api/todos", status_code=201)
async def create_todo(payload: TodoCreate, request: Request) -> dict:
    todo_id = str(uuid4())
    await execute(
        request,
        "INSERT INTO todos (id, title, is_done) VALUES (?, ?, ?)",
        (todo_id, payload.title.strip(), 0),
    )
    rows = await fetch_all(
        request,
        "SELECT id, title, is_done, created_at FROM todos WHERE id = ?",
        (todo_id,),
    )
    return rows[0]


@app.patch("/api/todos/{todo_id}")
async def toggle_todo(todo_id: str, payload: TodoUpdate, request: Request) -> dict:
    await execute(
        request,
        "UPDATE todos SET is_done = ? WHERE id = ?",
        (1 if payload.is_done else 0, todo_id),
    )
    rows = await fetch_all(
        request,
        "SELECT id, title, is_done, created_at FROM todos WHERE id = ?",
        (todo_id,),
    )
    if not rows:
        raise HTTPException(status_code=404, detail="Todo not found")
    return rows[0]


@app.put("/api/cache/{key}")
async def cache_put(key: str, payload: CacheWrite, request: Request) -> dict[str, bool]:
    env = request.scope.get("env")
    if not env or not hasattr(env, "APP_KV"):
        raise HTTPException(status_code=501, detail="KV binding is only available in Cloudflare runtime.")
    await env.APP_KV.put(key, payload.value, {"expirationTtl": payload.ttl_seconds})
    return {"ok": True}


@app.get("/api/cache/{key}")
async def cache_get(key: str, request: Request) -> dict[str, str | None]:
    env = request.scope.get("env")
    if not env or not hasattr(env, "APP_KV"):
        raise HTTPException(status_code=501, detail="KV binding is only available in Cloudflare runtime.")
    value = await env.APP_KV.get(key)
    return {"value": value}


@app.post("/api/jobs", status_code=202)
async def enqueue_job(payload: JobRequest, request: Request) -> dict[str, str | bool]:
    env = request.scope.get("env")
    if not env or not hasattr(env, "JOBS_QUEUE"):
        raise HTTPException(
            status_code=501,
            detail="Queues producer binding is only available in Cloudflare runtime.",
        )
    job_id = str(uuid4())
    message = {
        "id": job_id,
        "kind": payload.kind,
        "payload": payload.payload,
        "queued_at": datetime.now(tz=timezone.utc).isoformat(),
    }
    await env.JOBS_QUEUE.send(json.dumps(message))
    return {"queued": True, "job_id": job_id}


@app.get("/api/storage/ready")
async def storage_ready(request: Request) -> dict[str, bool]:
    env = request.scope.get("env")
    return {"has_r2_binding": bool(env and hasattr(env, "FILES"))}
