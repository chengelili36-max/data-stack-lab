# Data Stack Lab

Docker 기반 Modern Data Stack 실험 환경. 각 도구를 독립적으로 또는 조합하여 실행할 수 있다.

## Architecture

- `infra/` — 공유 인프라 (PostgreSQL, Redis, MinIO). 프로필 없이 항상 기동
- `stacks/` — 카테고리별 도구. 각각 Docker Compose profile로 선택적 기동
- `compose.yaml` — 루트 진입점. `include`로 모든 compose 파일 통합
- `recipes/` — 자주 쓰는 스택 조합 프리셋 (.env 파일)

## Quick Start

```bash
# 인프라만
docker compose up -d

# 레시피 사용
docker compose --env-file recipes/basic-analytics.env up -d

# 선택적
docker compose --profile dagster --profile metabase up -d

# 전체
docker compose --profile "*" up -d

# 종료
docker compose --profile "*" down
```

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
| `dagster` | Dagster (webserver + daemon) | ~1GB |
| `dbt` | dbt-core (postgres adapter) | ~256MB |
| `clickhouse` | ClickHouse OLAP | ~2GB |
| `trino` | Trino query engine | ~2GB |
| `metabase` | Metabase BI | ~1GB |
| `superset` | Apache Superset BI | ~1GB |
| `meltano` | Meltano EL | ~512MB |
| `airbyte` | Airbyte (placeholder — needs separate setup) | ~4GB+ |
| `kafka` | Apache Kafka + Kafka UI | ~1.2GB |
| `redpanda` | Redpanda + Console | ~1.2GB |
| `openmetadata` | OpenMetadata + Elasticsearch | ~1.5GB |
| `iceberg` | Iceberg REST Catalog | ~512MB |
| `jupyter` | JupyterLab | ~2GB |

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

## Conventions

- 컨테이너 이름은 `ds-` 접두사 사용
- 모든 포트는 `127.0.0.1`에 바인딩 (외부 노출 방지)
- DB 스토리지는 named volume 사용 (macOS 성능)
- 모든 서비스에 `deploy.resources.limits.memory` 설정
- healthcheck 필수 — `depends_on: condition: service_healthy` 사용

## Adding a New Stack

1. `stacks/<category>/<tool>/compose.yaml` 생성
2. 서비스에 `profiles: [<tool-name>]` 추가
3. `compose.yaml`에 `include` 추가
4. `.env`에 포트 변수 추가
5. 이 문서의 Profile/Port 테이블 업데이트
