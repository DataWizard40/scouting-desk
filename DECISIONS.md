# Decisions Made

## 2026-12-04: just over PowerShell scripts as the command runner
One justfile at the root lists every command (`just --list`) and runs the same on Windows, Mac and Linux CI, so the repo isn't tied to my machine. It also loads .env for every command. Trade-off: one extra tool to install, plus a setting so it uses PowerShell on Windows. I'll revisit if contributors can't install it.

## 2026-12-04: Postgres in Docker Compose over a native Windows install
The image and version are pinned in compose.yaml, so anyone who clones the repo gets an identical database with one command, and Postgres config never touches the host machine. The trade-off is that Docker Desktop must be running. I'll revisit if Docker Desktop causes problems on Windows that a native install would avoid.

## 2026-12-04: PostgreSQL 18 over 19
Local Docker and RDS should run the same major version so nothing behaves differently after deploy. 19 was released in November 2026 but is only in RDS's preview environment, which isn't for production; 18 is the newest version RDS fully supports, with standard support until February 2031. I'll revisit once RDS makes 19 generally available, and upgrade local and RDS together.

## 2026-12-01: Flat layout for services over src/ layout
Services are applications, not importable libraries, so they don't need to be built or installed. The trade-off is that the src/ layout catches import mistakes that the flat layout can hide. I'll revisit if a shared/ package is added, since other services would need to import it.

## 2026-11-29: Pinned uv to >=0.13.10,<0.14 over an exact version or no pin
uv is pre-1.0 and minor releases can break workflows, so the range allows patch fixes but blocks the next minor version. I'll revisit when uv 0.14 is released: read its release notes, then raise the range.

## 2026-11-29: Python 3.12 over 3.15 (uv's current default)
3.12 is the version I know best, which keeps the learning budget for agents, evals and AWS rather than the language. AWS Lambda supports 3.15 as of November 2026, and 3.13/3.14 would also work, so this is a deliberate familiarity choice rather than a constraint. I'll revisit if a dependency drops 3.12 support or the Lambda runtime approaches deprecation.

## 2026-11-20: One pyproject.toml per service in a uv workspace, over a single root pyproject or fully independent projects
Each service deploys separately with different dependencies (pybaseball and pandas only in ingest), so per-service projects keep the Lambda images small and limit each service to the packages it needs. The workspace's single root lockfile stops versions drifting between services. The main trade-off is that all services must agree on shared package versions. I'll revisit if two services need conflicting versions of the same package, or if a service moves to its own repo.

## 2026-11-20: Split API and agent into separate Lambdas; API inside the VPC, agent outside
A Lambda in a VPC has no internet access without a NAT gateway (~$30/mo), and only the agent needs the internet, to call Claude. Ingest needs both the internet (for pybaseball) and the database, so it runs as a Fargate task in a public subnet with access to RDS. The database itself is never reachable from the public internet. I'll revisit if traffic grows enough that ECS Fargate is cheaper than Lambda.

## 2026-11-20: Claude Haiku over a larger model for development
It's the cheapest Claude model while the loop is being built; the eval suite will show whether a bigger model is needed. I'll revisit if q001–q010 accuracy stalls below the 90% target.

## 2026-11-20: Postgres over DuckDB
This matches what a front-office customer would run in production, and RDS gives managed backups as well as IAM integration. DuckDB would be simpler and fast enough at this data size. I'll revisit if RDS is more than half the monthly AWS bill (to verify in Step 7).

## 2026-11-20: uv over pip + venv
It produces faster installs and has a lockfile by default, so the Docker build is reproducible. I'll revisit if the Docker build or CI can't install from uv.lock.
