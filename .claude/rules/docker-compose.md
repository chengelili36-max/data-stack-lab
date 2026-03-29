---
paths:
  - "**/compose.yaml"
  - "**/compose.yml"
  - "**/docker-compose.yaml"
  - "**/docker-compose.yml"
  - "**/Dockerfile"
---

# Docker Compose Rules

- All services must have `profiles: [<name>]` (except infra)
- Container names use `ds-` prefix: `container_name: ds-<tool>`
- Port binding: `127.0.0.1` + env var: `"127.0.0.1:${PORT:-XXXX}:YYYY"`
- DB storage must use named volumes (no bind mounts)
- `deploy.resources.limits.memory` required
- Shared infra dependencies: `depends_on: condition: service_healthy`
- Pin image versions (use specific tags, not `:latest`)
- Default restart policy: `restart: unless-stopped`
