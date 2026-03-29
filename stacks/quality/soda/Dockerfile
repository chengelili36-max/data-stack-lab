FROM python:3.11-slim

RUN pip install --no-cache-dir \
    soda-core-postgres>=3.3.0 \
    soda-core-duckdb>=3.3.0

WORKDIR /app

ENTRYPOINT ["soda"]
