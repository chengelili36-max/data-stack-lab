---
name: stack-logs
description: View and analyze logs from data stack services
argument-hint: <service-name> [--lines N] [--error]
user-invocable: true
---

# View Stack Logs

View and analyze logs from a specific data stack service.

## Arguments

- $1: Service name (e.g., `dagster-webserver`, `postgres`, `clickhouse`)
- `--lines N` or `-n N`: Number of lines (default: 50)
- `--error`: Filter for error/warning lines only

## Steps

1. Run `docker compose --profile "*" logs --tail=50 <service>`
2. If `--error` flag: grep for ERROR, WARN, Exception, Traceback
3. Analyze the logs and highlight any issues found
4. Suggest fixes for common error patterns
