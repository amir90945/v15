FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    TZ=Asia/Tehran

WORKDIR /app

# tzdata prevents ZoneInfo startup failures in slim images. gosu lets the
# entrypoint repair Railway volume ownership before dropping privileges.
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates \
        fonts-dejavu-core \
        gosu \
        tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && addgroup --system vordex \
    && adduser --system --ingroup vordex vordex

COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY . .
RUN mkdir -p /app/data/backups /app/logs \
    && chown -R vordex:vordex /app \
    && chmod +x /app/scripts/docker-entrypoint.sh \
    && ln -s /app/scripts/docker-entrypoint.sh /usr/local/bin/vordex-entrypoint

ENTRYPOINT ["vordex-entrypoint"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=3 \
  CMD python scripts/healthcheck.py --max-age 120 || exit 1

CMD ["python", "main.py"]
