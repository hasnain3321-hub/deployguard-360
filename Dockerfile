FROM python:3.12-alpine

RUN apk upgrade --no-cache

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_VERSION=1.0.0 \
    APP_HEALTH=healthy

RUN addgroup -S deployguard && \
    adduser -S -G deployguard deployguard

COPY --chown=deployguard:deployguard app/ /app/

USER deployguard

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s \
--start-period=5s --retries=3 \
CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health',timeout=2)"

CMD ["python", "server.py"]
