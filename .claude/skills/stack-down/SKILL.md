---
name: stack-down
description: Stop data stack services
argument-hint: [profile1] [profile2] ... [--clean]
user-invocable: true
---

# Stop Data Stack

Stop running data stack services.

## Arguments

$ARGUMENTS can be:
- Profile names to stop specific stacks
- `--clean` or `--volumes` to also remove volumes
- Empty: stops all services (preserves volumes)

## Steps

1. If specific profiles given: `docker compose --profile <name> down`
2. If `--clean` flag: `docker compose --profile "*" down -v --remove-orphans`
3. If empty: `docker compose --profile "*" down`
4. Run `docker compose ps` to confirm
