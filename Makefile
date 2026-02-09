SHELL := /bin/bash

.PHONY: install dev dev-edge lint test build migrate migrate-d1-local migrate-d1-remote bootstrap

install:
	pnpm install
	cd services/backend && uv sync

dev:
	pnpm dev

dev-edge:
	pnpm dev:edge

lint:
	pnpm lint

test:
	pnpm test

build:
	pnpm build

migrate:
	pnpm db:migrate:local

migrate-d1-local:
	pnpm db:migrate:d1:local

migrate-d1-remote:
	pnpm db:migrate:d1:remote

bootstrap:
	pnpm cf:bootstrap
