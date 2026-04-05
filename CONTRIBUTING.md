# Contributing to Data Stack Lab

Thank you for your interest in contributing! This guide will help you get started.

## Getting Started

### Prerequisites

- Docker Desktop with **16GB+ RAM** allocated
- Docker Compose v2.20+ (for `include` directive support)
- Git

### Setup

```bash
git clone https://github.com/kiyeonjeon21/data-stack-lab.git
cd data-stack-lab
docker compose up -d          # Start infrastructure
make basic-analytics           # Start a recipe
```

## How to Contribute

### 1. Pick an issue

Browse [open issues](https://github.com/kiyeonjeon21/data-stack-lab/issues) — look for the `good first issue` label if you're new.

### 2. Fork and branch

```bash
git checkout -b feature/your-feature-name
```

### 3. Make your changes

Follow the conventions below, then submit a pull request.

## Types of Contributions

### Adding a new tool

1. Create `stacks/<category>/<tool>/compose.yaml`
2. Add `profiles: [<tool-name>]` to all services
3. Add `include` path to root `compose.yaml`
4. Add port variable to `.env`
5. Update profile and port tables in `CLAUDE.md` and `README.md`

### Adding a sample pipeline

Fill an empty stack (Meltano, SQLMesh, Soda, Evidence) or create a cross-tool integration (e.g., Spark + Iceberg, Flink + Kafka).

### Improving documentation

Add scenario walkthroughs, troubleshooting guides, or notebook examples.

## Conventions

### Docker Compose

| Rule | Example |
|------|---------|
| Container names use `ds-` prefix | `container_name: ds-clickhouse` |
| Ports bind to `127.0.0.1` with env var | `"127.0.0.1:${PORT:-8123}:8123"` |
| Memory limits required on every service | `deploy.resources.limits.memory: 1G` |
| Image versions pinned (no `:latest`) | `image: trinodb/trino:467` |
| Healthcheck on services used in `depends_on` | `test: ["CMD", "curl", "--fail", "..."]` |
| Restart policy on long-running services | `restart: unless-stopped` |
| Init/migrate services | `restart: "no"` |

### Naming

- **Profile names**: lowercase, hyphen-free (e.g., `clickhouse`, `openmetadata`)
- **Port variables**: `TOOL_PORT` or `TOOL_HTTP_PORT` in `.env`
- **Volume names**: `tool_data` (snake_case)

### Code style

- YAML: 2-space indent
- Python: follow existing patterns in `producer.py` and `definitions.py`
- SQL: lowercase keywords, snake_case identifiers
- Notebooks: include markdown cells explaining each step

## Pull Request Process

1. Ensure `docker compose config` passes with your changes
2. Verify your service starts and reaches healthy state
3. Test on ARM64 (Apple Silicon) if possible, or note incompatibility
4. Fill out the PR template checklist
5. Link the related issue with `Closes #N`

## Questions?

Open a [discussion](https://github.com/kiyeonjeon21/data-stack-lab/discussions) or comment on an existing issue.
