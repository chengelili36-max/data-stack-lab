---
name: New Tool Request
about: Suggest a new data tool to add to the lab
title: "[New Tool] "
labels: enhancement, new-tool
assignees: ''
---

## Tool information

- **Name**: 
- **Category**: (e.g., orchestration, warehouse, visualization, ai, quality)
- **Docker image**: (e.g., `org/image:tag`)
- **Official docs**: (URL)
- **GitHub**: (URL)
- **License**: (e.g., Apache 2.0, MIT, AGPL)

## Why add this tool?

<!-- What gap does it fill? What can users learn from it? -->

## Resource requirements

- **RAM**: (e.g., ~1GB)
- **Services needed**: (e.g., 1 server, or 2: master + worker)
- **ARM64 support**: (yes / no / emulation needed)
- **External dependencies**: (e.g., needs Kafka running)

## Proposed configuration

```yaml
# Example compose.yaml snippet
services:
  tool-name:
    image: org/image:tag
    container_name: ds-tool-name
    profiles: [tool-name]
    ports:
      - "127.0.0.1:${TOOL_PORT:-XXXX}:YYYY"
    deploy:
      resources:
        limits:
          memory: 1G
    restart: unless-stopped
```

## Checklist

- [ ] Docker image exists and is actively maintained
- [ ] Runs on ARM64 (Apple Silicon)
- [ ] Not redundant with an existing tool in the project
- [ ] Port does not conflict with existing allocations (check `.env`)
