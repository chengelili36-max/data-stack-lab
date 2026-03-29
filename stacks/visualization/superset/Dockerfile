FROM apache/superset:latest

USER root
COPY requirements.txt /tmp/requirements.txt
ENV VIRTUAL_ENV=/app/.venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
RUN python -m ensurepip --upgrade && \
    python -m pip install --no-cache-dir -r /tmp/requirements.txt
USER superset
