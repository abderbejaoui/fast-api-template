# FastAPI Template

Production-grade FastAPI project template with strict quality gates, modern tooling, and excellent developer experience.

## Tech Stack

| Concern | Tool |
|---|---|
| Framework | FastAPI + Pydantic v2 |
| Package manager | uv |
| Linting & formatting | Ruff |
| Type checking | MyPy |
| Commit linting | Commitizen (Conventional Commits) |
| Pre-commit hooks | pre-commit |
| Testing | pytest + httpx |
| Containerisation | Docker + docker-compose |

## Quick Start

### Prerequisites

- Python 3.11+
- [uv](https://docs.astral.sh/uv/) installed

### Setup

```bash
# Clone the repo
git clone <repo-url> && cd fast-api-template

# Install all dependencies (including dev) + activate pre-commit hooks
make dev

# Copy environment file
cp .env.example .env
```

### Run the dev server

```bash
make run
# → http://localhost:8000
# → http://localhost:8000/docs  (Swagger UI)
```

### Run with Docker

```bash
make up      # starts app + MongoDB
make down    # stops everything
```

## Development

### Available Make commands

```
make install       Install production dependencies
make dev           Install all deps + set up pre-commit hooks
make format        Auto-format code with Ruff
make lint          Lint code with Ruff
make type-check    Run MyPy type checking
make check         Run all quality checks (lint + types)
make test          Run test suite
make cz            Interactive conventional commit
make run           Start dev server with hot-reload
make up            Start docker-compose services
make down          Stop docker-compose services
make clean         Remove caches and build artefacts
```

### Making commits

This project enforces **Conventional Commits**. Use the interactive helper:

```bash
make cz
```

Or write compliant messages manually:

```
feat: add user registration endpoint
fix: correct token expiration calculation
docs: update API examples in README
chore: bump ruff to v0.10
```

### Pre-commit hooks

Hooks run automatically on every commit:

| Hook | Stage | What it does |
|---|---|---|
| trailing-whitespace | pre-commit | Strips trailing spaces |
| end-of-file-fixer | pre-commit | Ensures newline at EOF |
| check-yaml / check-toml | pre-commit | Validates config files |
| check-added-large-files | pre-commit | Blocks files > 500 KB |
| check-merge-conflict | pre-commit | Catches conflict markers |
| detect-private-key | pre-commit | Prevents secret leaks |
| ruff (lint) | pre-commit | Lints + auto-fixes |
| ruff (format) | pre-commit | Formats code |
| mypy | pre-commit | Type checks |
| commitizen | commit-msg | Validates commit message |

## Project Structure

```
fast-api-template/
├── src/
│   ├── main.py              # App factory + router registration
│   ├── config/              # pydantic-settings
│   ├── database/            # MongoDB (index.py)
│   ├── utils/               # Shared helpers
│   └── modules/             # Feature modules (NestJS-style)
│       ├── health/
│       │   └── controller.py
│       └── demo/
│           ├── controllers/
│           ├── services/
│           ├── dtos/
│           └── schemas/
├── tests/
│   ├── conftest.py
│   └── test_health.py
├── .pre-commit-config.yaml
├── pyproject.toml
├── Makefile
├── Dockerfile
├── docker-compose.yml
├── .env.example
└── README.md
```

## License

MIT
