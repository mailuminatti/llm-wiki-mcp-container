# LLM Wiki MCP container

Container image for the MCP server shipped by [nashsu/llm_wiki](https://github.com/nashsu/llm_wiki/tree/main/mcp-server), wrapped with [Supergateway](https://github.com/supercorp-ai/supergateway) to expose Streamable HTTP. The upstream MCP server version is pinned to `0.4.26`; Supergateway is pinned to `4.3.0`.

The image listens on port `8000`, serves MCP at `/mcp`, and reports health at `/healthz`. It expects the LLM Wiki app to be reachable over the Docker network.

## Pull the image

```sh
docker pull ghcr.io/mailuminatti/llm-wiki-mcp-container:latest
```

The GitHub Actions workflow publishes `latest` for `main`, a version tag for `v*` Git tags, and an immutable short-SHA tag for each build.

## Portainer / Docker Compose

Use the same shared network as the LLM Wiki service and set the API token to the value configured in LLM Wiki. Keep the token in Portainer's stack environment variables or secrets; do not commit it to this repository.

```yaml
services:
  llm-wiki-mcp:
    image: ghcr.io/mailuminatti/llm-wiki-mcp-container:latest
    container_name: llm-wiki-mcp
    restart: unless-stopped
    depends_on:
      - llm-wiki
    ports:
      - "17730:8000"
    environment:
      LLM_WIKI_API_BASE_URL: http://llm-wiki:19828
      LLM_WIKI_API_TOKEN: ${LLM_WIKI_API_TOKEN}
      SUPERGATEWAY_API_KEY: ${LLM_WIKI_API_TOKEN}
```

Connect Streamable HTTP MCP clients to `http://<host>:17730/mcp`. The server-side API URL defaults to `http://llm-wiki:19828`; override it when the wiki service uses a different Docker DNS name or port. Enable the LLM Wiki local HTTP API and MCP access in the app settings.

## Build locally

```sh
docker build -t llm-wiki-mcp-container:local .
docker run --rm -p 17730:8000 \
  -e LLM_WIKI_API_BASE_URL=http://llm-wiki:19828 \
  -e LLM_WIKI_API_TOKEN="$LLM_WIKI_API_TOKEN" \
  -e SUPERGATEWAY_API_KEY="$LLM_WIKI_API_TOKEN" \
  llm-wiki-mcp-container:local
```

To update the upstream server, change `LLM_WIKI_VERSION` in the Dockerfile and the matching workflow build argument. To update Supergateway, change `SUPERGATEWAY_VERSION` in the Dockerfile.

The upstream MCP server is MIT licensed; see its [license](https://github.com/nashsu/llm_wiki/blob/main/LICENSE). Supergateway is also MIT licensed; see its [license](https://github.com/supercorp-ai/supergateway/blob/main/LICENSE).
