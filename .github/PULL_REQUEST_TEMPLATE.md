## What does this PR do?

<!-- Brief description of changes -->

## Related issue

Closes #

## Type of change

- [ ] New tool / stack
- [ ] Sample pipeline / integration
- [ ] Bug fix
- [ ] Documentation
- [ ] CI/CD / DevX

## Checklist

### General
- [ ] I have read the [CONTRIBUTING.md](../CONTRIBUTING.md) (if it exists)
- [ ] My changes follow the project conventions

### Docker Compose (if applicable)
- [ ] All services have `profiles: [<name>]`
- [ ] Container names use `ds-` prefix
- [ ] Ports bind to `127.0.0.1` with env var: `"127.0.0.1:${PORT:-XXXX}:YYYY"`
- [ ] `deploy.resources.limits.memory` is set on every service
- [ ] Docker image version is pinned (no `:latest`)
- [ ] `restart: unless-stopped` on long-running services
- [ ] Healthcheck defined for services used in `depends_on`

### Configuration (if applicable)
- [ ] New port variable added to `.env`
- [ ] New include path added to root `compose.yaml`
- [ ] Profile added to CLAUDE.md and README.md tables
- [ ] Port added to CLAUDE.md and README.md port maps

### Testing
- [ ] `docker compose config` passes with my changes
- [ ] Service starts and reaches healthy state
- [ ] Verified on ARM64 (Apple Silicon) or noted incompatibility
