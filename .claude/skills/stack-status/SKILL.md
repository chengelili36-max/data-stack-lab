---
name: stack-status
description: Show status of all data stack services, health, ports, and resource usage
user-invocable: true
---

# Data Stack Status

Show comprehensive status of the data stack.

## Steps

1. Run `docker compose --profile "*" ps` to show all services
2. Run `docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"` filtered by `ds-` prefix
3. Show a summary table with:
   - Service name
   - Status (running/stopped/unhealthy)
   - Port mapping
   - Memory usage
4. Highlight any unhealthy or stopped services
