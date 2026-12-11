# Decisions Made

## 2026-12-11: Player IDs from the Chadwick register; display names from Statcast's player_name
The Chadwick lookup (playerid_reverse_lookup) gives each player's Baseball Reference, FanGraphs and Retrosheet IDs, which Week 2 needs to connect Lahman. But it returns names in lowercase ("díaz", "edwin"), and title-casing them breaks real names ("McClanahan" becomes "Mcclanahan"), because the original capitalization isn't in the data. Statcast's player_name has correct capitalization and accents ("Díaz, Edwin"), so display names come from there, split on the first ", " to handle suffixes like "Acuña Jr., Ronald". Trade-off: player_name only covers pitchers. I'll revisit in Week 2, when the MLB Stats API can provide correctly capitalized names for every player.

## 2026-12-11: mlb_played_first/last stored as SMALLINT, converted from floats
The lookup returns debut and final seasons as floats (2016.0), because pandas uses floats for columns that can have missing values. They're stored as nullable SMALLINT so years read as years and missing values stay NULL. I'll revisit if a source starts returning partial seasons or non-year values.

## 2026-12-11: Foreign key from pitches.pitcher to players
A sample day (2025-06-01) found all 122 of 122 pitchers in the Chadwick register, so the risk of a missing player blocking the load is low. The foreign key guarantees every pitch has a named pitcher, so the agent can't return an unnamed ID. Trade-off: players must load before pitches, and a pitcher who debuts before the register updates would fail the load. I'll revisit if that happens.

## 2026-12-07: release_speed as NUMERIC(4,1) over REAL
Statcast reports speed to one decimal place, so NUMERIC(4,1) stores exactly what the source reports, and comparisons against eval answers are exact. REAL is smaller and faster but can store 101.4 as 101.40000153. I'll revisit if query performance on a full season becomes a problem.

## 2026-12-07: Keep pitches with no speed as NULL, and store description
Exploring one day (2025-06-01) found 7 of 4,215 rows with no release_speed, and they're two different things: 5 are automatic balls/strikes where no pitch was thrown, and 2 are real pitches with partial tracking. Dropping them would lose real game events, so they're kept with NULL speed, and description is stored so queries can exclude automatic_* rows when counting pitches thrown. I'll revisit if missing-speed rows grow beyond a small fraction over a full season.

## 2026-12-07: Store game_date as DATE, converted during ingest
Statcast returns game_date as a string. Storing a real DATE makes date ranges (first half vs. second half) correct by type, not by luck of the string format. I'll revisit if a source arrives with dates in another format.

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
