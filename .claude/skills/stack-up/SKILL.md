---
name: stack-up
description: Start data stack services by profile name or recipe
argument-hint: <profile|recipe> [profile2] ...
user-invocable: true
---

# Start Data Stack

Start one or more data stack profiles or a recipe.

## Arguments

$ARGUMENTS can be:
- Profile names: `dagster`, `metabase`, `clickhouse`, etc.
- Recipe names: `basic-analytics`, `streaming-pipeline`, `lakehouse`, `full-stack`
- Empty: starts infra only

## Steps

1. Read the project's compose.yaml to verify available profiles
2. If a recipe name is given, use `--env-file recipes/<name>.env`
3. If profile names are given, use `--profile <name>` for each
4. If empty, run `docker compose up -d` (infra only)
5. After starting, run `docker compose ps` to show status
6. Show relevant URLs and ports for the started services

## Recipes

- `basic-analytics` = Dagster + dbt + Metabase
- `streaming-pipeline` = Kafka + ClickHouse + Superset
- `lakehouse` = Meltano + dbt + Iceberg + Trino + Superset
- `full-stack` = Everything

## Example Commands

```bash
# Recipe
docker compose --env-file recipes/basic-analytics.env up -d

# Profiles
docker compose --profile dagster --profile metabase up -d

# Infra only
docker compose up -d
```
