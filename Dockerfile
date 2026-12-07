# syntax=docker/dockerfile:1

ARG NODE_VERSION=22
ARG LLM_WIKI_VERSION=0.4.26
ARG SUPERGATEWAY_VERSION=4.3.0

FROM node:${NODE_VERSION}-bookworm-slim AS build
ARG LLM_WIKI_VERSION
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /build
RUN git clone --depth 1 --branch "v${LLM_WIKI_VERSION}" \
      https://github.com/nashsu/llm_wiki.git llm_wiki
WORKDIR /build/llm_wiki/mcp-server
RUN npm ci \
    && npm run build \
    && npm prune --omit=dev

FROM node:${NODE_VERSION}-bookworm-slim AS runtime
ARG SUPERGATEWAY_VERSION
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && npm install --global "supergateway@${SUPERGATEWAY_VERSION}" \
    && npm cache clean --force
WORKDIR /app/mcp-server
COPY --from=build --chown=node:node /build/llm_wiki/mcp-server/package.json ./package.json
COPY --from=build --chown=node:node /build/llm_wiki/mcp-server/node_modules ./node_modules
COPY --from=build --chown=node:node /build/llm_wiki/mcp-server/dist ./dist
USER node
ENV LLM_WIKI_API_BASE_URL=http://llm-wiki:19828
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --retries=5 --start-period=30s \
    CMD curl -fsS http://127.0.0.1:8000/healthz || exit 1
ENTRYPOINT ["supergateway"]
CMD ["--stdio", "node /app/mcp-server/dist/src/index.js", "--outputTransport", "streamableHttp", "--host", "0.0.0.0", "--port", "8000", "--streamableHttpPath", "/mcp", "--stateful", "--healthEndpoint", "/healthz", "--healthCheck", "server", "--cors"]
