.PHONY: install dev format lint type-check check test cz run clean

## ---------- Setup -----------------------------------------------------------

install:  ## Install production dependencies
	uv sync --no-dev

dev:  ## Install all dependencies (including dev)
	uv sync
	uv run pre-commit install
	uv run pre-commit install --hook-type commit-msg

## ---------- Quality ---------------------------------------------------------

format:  ## Auto-format code with Ruff
	uv run ruff format src tests
	uv run ruff check --fix src tests

lint:  ## Lint code with Ruff (no auto-fix)
	uv run ruff check src tests

type-check:  ## Run MyPy type checking
	uv run mypy src

check: lint type-check  ## Run all quality checks (lint + types)
	@echo "✅ All checks passed"

## ---------- Testing ---------------------------------------------------------

test:  ## Run test suite
	uv run pytest -v

## ---------- Git / Commits ---------------------------------------------------

cz:  ## Interactive conventional commit via Commitizen
	uv run cz commit

## ---------- Run -------------------------------------------------------------

run:  ## Start the dev server with hot-reload
	uv run uvicorn main:app --reload --host 0.0.0.0 --port 8000 --app-dir src

## ---------- Docker ----------------------------------------------------------

up:  ## Start services with docker-compose
	docker compose up -d --build

down:  ## Stop docker-compose services
	docker compose down

## ---------- Cleanup ---------------------------------------------------------

clean:  ## Remove caches and build artefacts
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	rm -rf .ruff_cache .mypy_cache .pytest_cache dist build *.egg-info

## ---------- Help ------------------------------------------------------------

help:  ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'
