---
paths:
  - "**/compose.yaml"
  - "**/compose.yml"
  - "**/docker-compose.yaml"
  - "**/docker-compose.yml"
  - "**/Dockerfile"
---

# Docker Compose Rules

- 모든 서비스에 `profiles: [<name>]` 필수 (infra 제외)
- 컨테이너 이름은 `ds-` 접두사: `container_name: ds-<tool>`
- 포트 바인딩은 `127.0.0.1` + 환경변수: `"127.0.0.1:${PORT:-XXXX}:YYYY"`
- DB 스토리지는 named volume 사용 (bind mount 금지)
- `deploy.resources.limits.memory` 필수
- 공유 infra 의존 시 `depends_on: condition: service_healthy`
- 이미지 버전 명시 (`:latest` 대신 구체적 태그 권장)
- `restart: unless-stopped` 기본 적용
