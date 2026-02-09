"use client";

import { FormEvent, useCallback, useEffect, useMemo, useState } from "react";

type Health = {
  ok: boolean;
  runtime: string;
};

type Todo = {
  id: string;
  title: string;
  is_done: number | boolean;
  created_at: string;
};

const FALLBACK_API_BASE = "http://localhost:8000";

export default function Home() {
  const apiBase = useMemo(
    () => process.env.NEXT_PUBLIC_API_BASE_URL ?? FALLBACK_API_BASE,
    [],
  );

  const [health, setHealth] = useState<Health | null>(null);
  const [todos, setTodos] = useState<Todo[]>([]);
  const [title, setTitle] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const refresh = useCallback(async () => {
    setLoading(true);
    setError("");
    try {
      const [healthRes, todoRes] = await Promise.all([
        fetch(`${apiBase}/health`),
        fetch(`${apiBase}/api/todos`),
      ]);
      if (!healthRes.ok || !todoRes.ok) {
        throw new Error("Backend is unavailable. Check backend dev server and API URL.");
      }
      const healthData = (await healthRes.json()) as Health;
      const todoData = (await todoRes.json()) as { items: Todo[] };
      setHealth(healthData);
      setTodos(todoData.items ?? []);
    } catch (err) {
      const message = err instanceof Error ? err.message : "Unknown error";
      setError(message);
    } finally {
      setLoading(false);
    }
  }, [apiBase]);

  useEffect(() => {
    void refresh();
  }, [refresh]);

  async function createTodo(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const nextTitle = title.trim();
    if (!nextTitle) return;

    setLoading(true);
    setError("");
    try {
      const response = await fetch(`${apiBase}/api/todos`, {
        method: "POST",
        headers: {
          "content-type": "application/json",
        },
        body: JSON.stringify({ title: nextTitle }),
      });
      if (!response.ok) throw new Error("Failed to create todo item.");
      setTitle("");
      await refresh();
    } catch (err) {
      const message = err instanceof Error ? err.message : "Unknown error";
      setError(message);
      setLoading(false);
    }
  }

  async function toggleTodo(item: Todo) {
    setLoading(true);
    setError("");
    try {
      const response = await fetch(`${apiBase}/api/todos/${item.id}`, {
        method: "PATCH",
        headers: {
          "content-type": "application/json",
        },
        body: JSON.stringify({ is_done: !Boolean(item.is_done) }),
      });
      if (!response.ok) throw new Error("Failed to update todo item.");
      await refresh();
    } catch (err) {
      const message = err instanceof Error ? err.message : "Unknown error";
      setError(message);
      setLoading(false);
    }
  }

  return (
    <main className="page-shell">
      <section className="hero-card">
        <p className="eyebrow">Starter Default Monorepo</p>
        <h1>Next.js + FastAPI + Cloudflare, prewired for your flow.</h1>
        <p className="lead">
          Frontend runs with Next.js and deploys via OpenNext. Backend runs locally with
          uvicorn or at edge with Python Workers. Data path is SQLite locally and D1 in
          Cloudflare.
        </p>
        <div className="chip-row">
          <span className="chip">API: {apiBase}</span>
          <span className={`chip ${health?.ok ? "chip-good" : "chip-warn"}`}>
            {health ? `Backend: ${health.runtime}` : "Backend: checking..."}
          </span>
        </div>
      </section>

      <section className="panel">
        <h2>Quick Todo Smoke Test</h2>
        <p className="muted">
          This validates your app wiring end-to-end before you start building.
        </p>

        <form onSubmit={createTodo} className="todo-form">
          <input
            value={title}
            onChange={(event) => setTitle(event.target.value)}
            placeholder="Ship real project idea..."
            aria-label="New todo title"
          />
          <button type="submit" disabled={loading}>
            Add
          </button>
        </form>

        {error ? <p className="error">{error}</p> : null}

        <div className="todo-list">
          {todos.length === 0 ? <p className="muted">No todos yet.</p> : null}
          {todos.map((item) => (
            <button
              key={item.id}
              type="button"
              className={`todo-item ${item.is_done ? "done" : ""}`}
              onClick={() => void toggleTodo(item)}
              disabled={loading}
            >
              <span>{item.title}</span>
              <small>{new Date(item.created_at).toLocaleString()}</small>
            </button>
          ))}
        </div>
      </section>
    </main>
  );
}
