---
name: Bug Report
about: Report a broken stack, container crash, or configuration issue
title: "[Bug] "
labels: bug
assignees: ''
---

## Environment

- **OS**: (e.g., macOS 15.x ARM64, Ubuntu 24.04 x86_64)
- **Docker Desktop version**: (e.g., 4.38.0)
- **Docker Compose version**: (e.g., v2.32.0)
- **Docker RAM allocation**: (e.g., 16GB)

## Which recipe/profile?

- Recipe used: (e.g., `basic-analytics`, `streaming-pipeline`, or custom `--profile`)
- Profiles active: (e.g., `dagster, dbt, metabase`)

## What happened?

<!-- Describe the issue clearly -->

## Steps to reproduce

1. `docker compose up -d`
2. `docker compose --profile ... up -d`
3. ...

## Expected behavior

<!-- What should have happened -->

## Logs

```
<!-- Paste relevant output from: docker compose logs <service> --tail 50 -->
```

## Additional context

<!-- Screenshots, docker stats output, etc. -->
