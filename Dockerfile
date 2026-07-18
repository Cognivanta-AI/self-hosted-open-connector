ARG OPEN_CONNECTOR_IMAGE=ghcr.io/oomol-lab/open-connector:latest

FROM ${OPEN_CONNECTOR_IMAGE}

LABEL org.opencontainers.image.title="Self-hosted OpenConnector for Coolify"
LABEL org.opencontainers.image.description="One-click Coolify wrapper for OOMOL OpenConnector"
LABEL org.opencontainers.image.source="https://github.com/oomol-lab/open-connector"

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000
ENV OOMOL_CONNECT_DATA_DIR=/app/data

EXPOSE 3000
VOLUME ["/app/data"]
