#!/usr/bin/env bash
set -euo pipefail

echo "Installing JS dependencies..."
pnpm install

echo "Installing Python dependencies..."
(cd services/backend && uv sync)

echo "Applying local SQLite migrations..."
pnpm db:migrate:local

echo
echo "Local bootstrap complete."
echo "Run: pnpm dev"
