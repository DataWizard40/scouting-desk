set dotenv-load

[windows]
set shell := ["powershell.exe", "-NoLogo", "-Command"]

# List available commands
default:
    @just --list

# Start Postgres database
db-up:
    docker compose up -d

# Stop Postgres database (data is kept)
db-down:
    docker compose down

# Open a shell to the Postgres database
db-shell:
    docker compose exec db psql -U {{ env('POSTGRES_USER') }} -d {{ env('POSTGRES_DB') }}

# Check code for lint errors
lint:
    uv run ruff check .

# Format all Python code
fmt:
    uv run ruff format .

# Run the test suite
test:
    uv run pytest