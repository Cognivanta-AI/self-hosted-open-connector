# syntax=docker/dockerfile:1
FROM node:24.22.3-alpine@sha256:116b800c3754b440ee0aa3ed2f20f5bf3d99a554bfd9adeea09ea8017f6e85f5 AS build

WORKDIR /app
RUN apk add --no-cache patch
ADD --checksum=sha256:f5888a9e1812d4808a6b052b50cd24daff6d34cb8177fa54e608f127972cc741 https://codeload.github.com/oomol-lab/open-connector/tar.gz/3d673b103d5c14b4ade6b8fc4802fcbdafe62091 /tmp/upstream.tar.gz
COPY patches/upstream-dependencies.patch /tmp/upstream-dependencies.patch
RUN tar -xzf /tmp/upstream.tar.gz --strip-components=1 \
    && patch -p1 < /tmp/upstream-dependencies.patch \
    && npm ci --ignore-scripts --no-audit
RUN npm run generate:catalog && npm run build && npm run build --workspace web

FROM node:24.22.3-alpine@sha256:116b800c3754b440ee0aa3ed2f20f5bf3d99a554bfd9adeea09ea8017f6e85f5

LABEL org.opencontainers.image.title="Self-hosted OpenConnector for Coolify" \
      org.opencontainers.image.source="https://github.com/Cognivanta-AI/self-hosted-open-connector" \
      org.opencontainers.image.version="1.11.0" \
      org.opencontainers.image.licenses="LicenseRef-OpenConnector"

WORKDIR /app
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000 OOMOL_CONNECT_DATA_DIR=/app/data

COPY --from=build /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit \
    && npm cache clean --force \
    && install -d -m 0700 -o node -g node /app/data
COPY --from=build /app/LICENSE.txt /app/LICENSE-APACHE-2.0.txt /app/NOTICE.md ./
COPY --from=build /app/scripts/healthcheck.ts /app/scripts/ensure-generated.ts /app/scripts/runtime-data.ts ./scripts/
COPY --from=build /app/migrations ./migrations
COPY --from=build /app/src ./src
COPY --from=build /app/catalog ./catalog
COPY --from=build /app/dist ./dist
COPY --from=build --chmod=755 /app/docker/entrypoint.sh /usr/local/bin/open-connector-upstream
COPY --chmod=755 docker/entrypoint.sh /usr/local/bin/open-connector

USER node
VOLUME ["/app/data"]
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["node", "scripts/healthcheck.ts"]
ENTRYPOINT ["/usr/local/bin/open-connector"]
CMD ["serve"]
