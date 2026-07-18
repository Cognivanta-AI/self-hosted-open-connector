ARG OPEN_CONNECTOR_IMAGE=ghcr.io/oomol-lab/open-connector:latest

FROM ${OPEN_CONNECTOR_IMAGE}

LABEL org.opencontainers.image.title="Self-hosted OpenConnector for Coolify"
LABEL org.opencontainers.image.description="Coolify-ready self-hosted OpenConnector deployment template for MCP, OpenAPI actions, OAuth connectors, API integrations, Docker Compose, private automation servers, and AI agent workflows"
LABEL org.opencontainers.image.source="https://github.com/oomol-lab/open-connector"
LABEL org.opencontainers.image.keywords="openconnector,open-connector,self-hosted,coolify,docker-compose,mcp,model-context-protocol,openapi,oauth,api-integrations,automation,ai-agents,oomol"

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000
ENV OOMOL_CONNECT_DATA_DIR=/app/data

EXPOSE 3000
VOLUME ["/app/data"]
