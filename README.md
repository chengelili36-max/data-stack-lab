# Data Stack Lab

Docker 기반 Modern Data Stack 실험 환경. 14개 데이터 도구를 독립적으로 또는 조합하여 실행할 수 있다.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        compose.yaml                         │
│                     (include + profiles)                    │
├─────────┬───────────────────────────────────────────────────┤
│  infra/ │  PostgreSQL · Redis · MinIO (항상 기동)           │
├─────────┼───────────────────────────────────────────────────┤
│ stacks/ │  각 도구별 compose.yaml (profile로 선택적 기동)   │
│         │  orchestration/ airflow, dagster                  │
│         │  transformation/ dbt                              │
│         │  warehouse/ clickhouse, trino                     │
│         │  visualization/ metabase, superset                │
│         │  ingestion/ meltano, airbyte                      │
│         │  streaming/ kafka, redpanda                       │
│         │  catalog/ openmetadata                            │
│         │  storage/ iceberg                                 │
│         │  notebook/ jupyter                                │
├─────────┼───────────────────────────────────────────────────┤
│ recipes/│  조합 프리셋 (.env 파일)                          │
└─────────┴───────────────────────────────────────────────────┘
```

## Quick Start

```bash
# 인프라만 (PostgreSQL + Redis + MinIO)
docker compose up -d

# 레시피 사용
docker compose --env-file recipes/basic-analytics.env up -d

# 선택적 프로필
docker compose --profile dagster --profile metabase up -d

# 전체
docker compose --profile "*" up -d

# 종료
docker compose --profile "*" down
```

## Scenarios (검증 완료)

### 1. Batch Analytics — dbt + PostgreSQL + Metabase

```bash
make basic-analytics
docker compose exec dbt dbt seed && dbt run && dbt test
```

E-commerce 샘플 데이터(고객 25명, 주문 50건, 상품 20개)로 ELT 파이프라인 구현.

| Layer | Models | Type |
|-------|--------|------|
| `raw.*` | customers, products, orders, order_items | seed (CSV → table) |
| `stg.*` | stg_customers, stg_orders, stg_order_items, stg_products | view |
| `marts.*` | fct_orders, dim_customers, mart_revenue_daily, mart_top_products | table |

- **24개 dbt 테스트** 전부 PASS (unique, not_null, relationships, accepted_values)
- Metabase(:3030)에서 SQL Lab + 차트 생성 확인

### 2. Streaming Pipeline — Kafka + ClickHouse + Superset

```bash
make streaming-pipeline
```

가짜 클릭스트림 이벤트(5 events/sec)가 실시간으로 흐르는 파이프라인.

```
Python Producer → Kafka (clickstream-events 토픽)
                    → ClickHouse Kafka Engine (실시간 소비)
                       → MaterializedView → MergeTree (영구 저장)
                          → clickstream_hourly (집계 뷰)
```

- Kafka UI(:8081)에서 토픽/메시지 확인
- Superset(:8088)에서 ClickHouse SQL Lab 쿼리 확인

### 3. Lakehouse — Iceberg + Trino + MinIO + Superset

```bash
docker compose --profile iceberg --profile trino up -d
```

PostgreSQL marts 데이터를 Trino CTAS로 Iceberg 테이블에 저장. Parquet 파일이 MinIO `warehouse` 버킷에 저장됨.

```sql
-- Trino에서 실행
CREATE TABLE iceberg.analytics.customers AS
SELECT * FROM postgresql.marts.dim_customers;
```

- Trino(:8090) → Iceberg REST catalog → MinIO(S3)
- Superset(:8088)에서 `trino://trino@ds-trino:8080/iceberg` 연결 확인
- Cross-catalog 쿼리: Trino에서 PostgreSQL + Iceberg 동시 JOIN 가능

### 4. Jupyter Notebooks — 대화형 분석

```bash
docker compose --profile jupyter up -d
# http://localhost:8888 (token: datastack)
```

3개 시나리오별 예제 노트북 포함:

| Notebook | 데이터 소스 | 내용 |
|----------|-----------|------|
| `01-batch-analytics.ipynb` | PostgreSQL | dbt marts 쿼리, 매출 추이, Top 고객, 상품별 매출 |
| `02-streaming-analytics.ipynb` | ClickHouse | 클릭스트림 분석, 디바이스/국가별 트래픽, 인기 페이지 |
| `03-lakehouse-query.ipynb` | Trino/Iceberg | Iceberg 테이블 쿼리, Cross-catalog JOIN (PG + Iceberg) |

커스텀 Dockerfile에 warehouse 드라이버 포함: `psycopg2`, `clickhouse-connect`, `trino`, `sqlalchemy`

### 5. Dagster-dbt Orchestration

```bash
docker compose --profile dagster up -d
# http://localhost:3000
```

dbt 모델을 Dagster asset으로 관리. `dagster-dbt` 라이브러리로 통합.

```
dagster-code (gRPC:4000) → dbt project 마운트
dagster-webserver (:3000) → UI에서 asset materialization
dagster-daemon → 스케줄/센서 실행
```

- `@dbt_assets` 데코레이터로 dbt 모델 자동 탐색
- PostgreSQL 백엔드 (run/event/schedule storage)

## Make Commands

```bash
make help              # 사용 가능한 명령어 목록
make infra             # 인프라만 시작
make basic-analytics   # Dagster + dbt + Metabase
make streaming-pipeline # Kafka + ClickHouse + Superset
make lakehouse         # Meltano + dbt + Iceberg + Trino + Superset
make ps                # 실행 중인 컨테이너
make ports             # 포트 맵
make logs SVC=<name>   # 로그 확인
make psql              # PostgreSQL 접속
make clean             # 전체 정리 (볼륨 포함)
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
| `airbyte` | Airbyte (placeholder) | ~4GB+ |
| `kafka` | Apache Kafka + Kafka UI + Producer | ~1.2GB |
| `redpanda` | Redpanda + Console | ~1.2GB |
| `openmetadata` | OpenMetadata + Elasticsearch | ~1.5GB |
| `iceberg` | Iceberg REST Catalog | ~512MB |
| `jupyter` | JupyterLab | ~2GB |

## Port Map

| Service | Port | Credentials |
|---------|------|-------------|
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

## Project Structure

```
data-stack-lab/
├── compose.yaml                 # Root entry point (include + profiles)
├── .env                         # Shared environment variables
├── Makefile                     # Convenience commands
├── CLAUDE.md                    # Claude Code project instructions
│
├── infra/                       # Shared infrastructure (always running)
│   ├── compose.yaml             # PostgreSQL, Redis, MinIO, minio-init
│   └── init-databases.sh        # Auto-create multiple databases
│
├── stacks/
│   ├── orchestration/
│   │   ├── airflow/compose.yaml
│   │   └── dagster/
│   │       ├── compose.yaml + dagster.yaml + workspace.yaml
│   │       └── code/            # Dagster-dbt code location (gRPC server)
│   ├── transformation/
│   │   └── dbt/
│   │       ├── compose.yaml + Dockerfile + profiles.yml
│   │       └── project/         # dbt project (seeds, models, macros, tests)
│   ├── warehouse/
│   │   ├── clickhouse/compose.yaml + init/01_create_tables.sql
│   │   └── trino/compose.yaml + catalog/*.properties
│   ├── visualization/
│   │   ├── metabase/compose.yaml
│   │   └── superset/compose.yaml + Dockerfile + requirements.txt
│   ├── ingestion/
│   │   ├── airbyte/compose.yaml (placeholder)
│   │   └── meltano/compose.yaml
│   ├── streaming/
│   │   ├── kafka/compose.yaml + producer/ (Dockerfile, producer.py)
│   │   └── redpanda/compose.yaml
│   ├── catalog/
│   │   └── openmetadata/compose.yaml
│   ├── storage/
│   │   └── iceberg/compose.yaml
│   └── notebook/
│       └── jupyter/
│           ├── compose.yaml + Dockerfile + requirements.txt
│           └── notebooks/       # 3 example notebooks (PG, CH, Trino)
│
├── recipes/                     # Stack combination presets
│   ├── basic-analytics.env      # dagster, dbt, metabase
│   ├── streaming-pipeline.env   # kafka, clickhouse, superset
│   ├── full-lakehouse.env       # meltano, dbt, iceberg, trino, superset
│   └── full-stack.env           # everything
│
└── .claude/                     # Claude Code configuration
    ├── settings.json            # Permissions, hooks, plugins
    ├── agents/                  # docker-infra, stack-builder, data-explorer
    ├── skills/                  # /stack-up, /stack-down, /stack-status, /stack-logs
    └── rules/                   # Docker Compose conventions
```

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
5. Update this document's Profile/Port tables

## Claude Code Integration

This project includes Claude Code configuration for streamlined development:

- **Skills**: `/stack-up`, `/stack-down`, `/stack-status`, `/stack-logs`
- **Agents**: `docker-infra` (debugging), `stack-builder` (add tools), `data-explorer` (query data)
- **Rules**: Docker Compose conventions auto-loaded when editing compose files
- **Plugins**: data-engineering, code-review, github, pyright-lsp, and more

## Requirements

- Docker Desktop with **8GB+ RAM** allocated (12GB+ for streaming + lakehouse)
- Docker Compose v2.20+ (for `include` directive support)
