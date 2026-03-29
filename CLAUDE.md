# Data Stack Lab

Docker-based Modern Data Stack experimentation environment. Run each tool independently or in combination.

## Architecture

- `infra/` — Shared infrastructure (PostgreSQL, Redis, MinIO). Always running without profiles
- `stacks/` — Tools by category. Selectively started via Docker Compose profiles
- `compose.yaml` — Root entry point. Integrates all compose files via `include`
- `recipes/` — Frequently used stack combination presets (.env files)

## Quick Start

```bash
# Infrastructure only
docker compose up -d

# Use a recipe
docker compose --env-file recipes/basic-analytics.env up -d

# Selective
docker compose --profile dagster --profile metabase up -d

# Everything
docker compose --profile "*" up -d

# Shut down
docker compose --profile "*" down
```

## Make Commands

```bash
make help              # List available commands
make infra             # Start infrastructure only
make basic-analytics   # Dagster + dbt + Metabase
make streaming-pipeline # Kafka + ClickHouse + Superset
make lakehouse         # Meltano + dbt + Iceberg + Trino + Superset
make ps                # Running containers
make ports             # Port map
make logs SVC=<name>   # View logs
make psql              # Connect to PostgreSQL
make clean             # Full cleanup (including volumes)
```

## Available Profiles

| Profile | Description | RAM |
|---------|-------------|-----|
| `airflow` | Apache Airflow (webserver + scheduler + worker) | ~2GB |
| `dagster` | Dagster (webserver + daemon + dbt code location) | ~1.5GB |
| `dbt` | dbt-core (postgres adapter) | ~256MB |
| `clickhouse` | ClickHouse OLAP | ~2GB |
| `trino` | Trino query engine | ~2GB |
| `metabase` | Metabase BI | ~1GB |
| `superset` | Apache Superset BI | ~1GB |
| `meltano` | Meltano EL | ~512MB |
| `airbyte` | Airbyte (placeholder — needs separate setup) | ~4GB+ |
| `kafka` | Apache Kafka + Kafka UI + Producer | ~1.2GB |
| `redpanda` | Redpanda + Console | ~1.2GB |
| `openmetadata` | OpenMetadata + Elasticsearch | ~1.5GB |
| `iceberg` | Iceberg REST Catalog | ~512MB |
| `jupyter` | JupyterLab | ~2GB |
| `qdrant` | Qdrant vector database | ~2GB |
| `mlflow` | MLflow experiment tracking + model registry | ~2GB |
| `langfuse` | Langfuse LLM observability | ~1GB |
| `spark` | Apache Spark (master + worker) | ~3GB |
| `flink` | Apache Flink (jobmanager + taskmanager) | ~2GB |
| `presto` | PrestoDB query engine | ~2GB |
| `debezium` | Debezium CDC (Kafka Connect) | ~1GB |
| `lakefs` | lakeFS data versioning | ~512MB |
| `sqlmesh` | SQLMesh (dbt alternative) | ~512MB |
| `soda` | Soda Core data quality (CLI) | ~256MB |
| `marquez` | Marquez lineage (API + Web) | ~768MB |
| `evidence` | Evidence code-first BI | ~512MB |

## Port Map

| Service | Port | Default Credentials |
|---------|------|-------------------|
| PostgreSQL | 5432 | admin / admin |
| Redis | 6379 | — |
| MinIO Console | 9001 | minioadmin / minioadmin |
| Airflow | 8080 | admin / admin |
| Dagster | 3000 | — |
| ClickHouse | 8123 | default / (empty) |
| Trino | 8090 | — |
| Metabase | 3030 | (setup wizard) |
| Superset | 8088 | admin / admin |
| Meltano | 5050 | — |
| Kafka UI | 8081 | — |
| Redpanda Console | 8082 | — |
| OpenMetadata | 8585 | — |
| Iceberg REST | 8181 | — |
| Jupyter | 8888 | token: datastack |
| Qdrant | 6333 | — |
| MLflow | 5005 | — |
| Langfuse | 3002 | (setup wizard) |
| Spark Master UI | 8180 | — |
| Flink Dashboard | 8083 | — |
| PrestoDB | 8084 | — |
| Debezium Connect | 8085 | — |
| lakeFS | 8001 | (setup wizard) |
| SQLMesh | 8800 | — |
| Marquez Web | 3001 | — |
| Evidence | 3333 | — |

## Conventions

- Container names use `ds-` prefix
- All ports bind to `127.0.0.1` (no external exposure)
- DB storage uses named volumes (macOS performance)
- All services have `deploy.resources.limits.memory`
- Healthcheck required — `depends_on: condition: service_healthy`
- Docker image versions are pinned (no `:latest` tags)

## Adding a New Stack

1. Create `stacks/<category>/<tool>/compose.yaml`
2. Add `profiles: [<tool-name>]` to services
3. Add `include` path to root `compose.yaml`
4. Add port variable to `.env`
5. Update Profile/Port tables in this document
