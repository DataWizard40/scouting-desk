# Scouting Desk

A natural-language analytics assistant for a baseball front office. Ask a question in plain English and get a sourced answer built from Statcast, Lahman and MLB Stats API data. It is designed to mimic a real-world scenario.

> **Status:** in progress (walking skeleton). See `docs/` for the discovery doc and `DECISIONS.md` for design decisions.

## Getting started

### Prerequisites
- [uv](https://docs.astral.sh/uv/) 0.13.10 or later. It installs the right Python version for you.
- [Docker Desktop](https://www.docker.com/products/docker-desktop/). On Windows it needs WSL 2.
- [just](https://just.systems/), the command runner.
- An [Anthropic API key](https://platform.claude.com/docs/en/get-api-key).

### Setup
1. Clone the repo and `cd` into it.
2. Copy the example environment file and add your API key:
   - macOS/Linux: `cp .env.example .env`
   - Windows (PowerShell): `Copy-Item .env.example .env`
3. Install dependencies for every service: `uv sync --all-packages`
4. Start the database: `just db-up`
5. See every available command: `just`

`just db-shell` opens a psql prompt if you want to look at the database directly.