<p align="center">
  <a href="https://github.com/oomol-lab/open-connector">
    <img src="https://raw.githubusercontent.com/oomol-lab/open-connector/main/assets/open-console-en.jpg" alt="OpenConnector connector catalog dashboard" width="920">
  </a>
</p>

<p align="center">
  <a href="https://github.com/oomol-lab/open-connector">OpenConnector upstream</a> |
  <a href="https://oomol.com/en/docs/openconnector-self-hosting/">Self-hosting guide</a> |
  <a href="https://coolify.io">Coolify</a> |
  <a href="https://buymeacoffee.com/genildof">Buy Me a Coffee</a>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <a href="https://github.com/oomol-lab/open-connector"><img alt="OpenConnector" src="https://img.shields.io/badge/OpenConnector-self--hosted-7d7fe9"></a>
  <a href="Dockerfile"><img alt="Docker Build" src="https://img.shields.io/badge/Docker-build-111827"></a>
  <a href="https://coolify.io"><img alt="Coolify" src="https://img.shields.io/badge/Coolify-one--click-38bdf8"></a>
  <img alt="MCP ready" src="https://img.shields.io/badge/MCP-ready-16a34a">
  <img alt="OpenAPI" src="https://img.shields.io/badge/OpenAPI-3.1-6BA539">
</p>

# Self-Hosted OpenConnector for Coolify

Deploy OOMOL OpenConnector on Coolify in one click: a private connector gateway for AI agents, MCP clients, OpenAPI tools, internal automations, and secure app integrations. This repository is an opinionated Coolify deployment wrapper for [`oomol-lab/open-connector`](https://github.com/oomol-lab/open-connector), tuned for persistent SQLite storage, generated Coolify secrets, public OAuth callback URLs, health checks, and a low-friction production launch.

OpenConnector lets your agents connect once and use everywhere. It centralizes credentials, OAuth clients, runtime tokens, action policies, tool schemas, execution history, provider accounts, and MCP/HTTP access in your own infrastructure instead of scattering provider secrets across prompts, scripts, browser sessions, or automation servers.

## Discovery Metadata

Self-hosted OpenConnector deployment template for Coolify, Docker Compose, MCP, OpenAPI, API integrations, OAuth connectors, agent tools, AI workflows, and private automation servers.

Keywords: openconnector, open-connector, self-hosted openconnector, self hosted open connector, OpenConnector self hosting, Coolify OpenConnector, OpenConnector Coolify, Docker Compose OpenConnector, MCP server, Model Context Protocol, OpenAPI actions, API connector hub, OAuth connector server, self-hosted integrations, automation connectors, private API gateway, agent integrations, AI automation, OOMOL OpenConnector, local connector platform.

## Why This Exists

This template is for builders who want the fastest path from GitHub to a running OpenConnector console on Coolify.

- **One-click Coolify deploy:** compose-first structure with Coolify magic variables for URL, admin token, and encryption key.
- **Private AI connector gateway:** expose app actions to agents over MCP, HTTP, OpenAPI, and SDK clients while keeping provider credentials server-side.
- **Persistent runtime data:** Docker volume mounted at `/app/data`, where OpenConnector stores `connect.sqlite`.
- **OAuth-ready public origin:** `OOMOL_CONNECT_ORIGIN` is wired to the Coolify service URL so provider callbacks resolve correctly.
- **Agent-safe operations:** configure allowlists, blocklists, runtime tokens, JWT validation, transit file limits, and audit retention from environment variables.
- **Patched image:** Compose builds a pinned OpenConnector release with a reviewed dependency patch. The runtime runs as an unprivileged user.

## What You Get

| Capability | Endpoint or setting |
| --- | --- |
| Web Console | `https://your-coolify-domain` |
| API docs | `/docs` |
| Health check | `/health` |
| MCP entrypoint | `/mcp` |
| Action API | `/v1/actions/*` |
| Admin API | `/api/*` |
| Runtime data | `/app/data/connect.sqlite` |
| Container port | `3000` |

Use it for AI agent integrations, local-first automation, internal tool calling, private MCP gateways, no-code/low-code backends, GitHub automation, Gmail and Notion workflows, Slack bots, CRM actions, database tools, and any workflow where credentials should remain under your operational control.

## Dashboard Preview

<p align="center">
  <img src="https://raw.githubusercontent.com/oomol-lab/open-connector/main/assets/overview-page-en.jpg" alt="OpenConnector runtime overview dashboard" width="920">
</p>

## One-Click Deploy on Coolify

1. Create a new Coolify resource from a public Git repository.
2. Point Coolify to this repository.
3. Select **Docker Compose** as the build pack.
4. Keep `docker-compose.yaml` as the compose file.
5. Configure the service domain to use HTTPS. Coolify routes it to port `3000`.
6. Deploy and use the generated admin token to sign in. Keep the bootstrap runtime token private and create scoped tokens for agents under **Access**.

Coolify can generate these values. Explicit `OOMOL_CONNECT_*` settings take precedence.

| Variable | Purpose |
| --- | --- |
| `SERVICE_URL_OPENCONNECTOR_3000` | HTTPS origin routed to container port `3000`. Set `OOMOL_CONNECT_ORIGIN` explicitly if needed. |
| `SERVICE_REALBASE64_64_OPENCONNECTOR` | Source for `OOMOL_CONNECT_ENCRYPTION_KEY`. |
| `SERVICE_PASSWORD_64_OPENCONNECTOR` | Source for `OOMOL_CONNECT_ADMIN_TOKEN`. |
| `SERVICE_PASSWORD_64_OPENCONNECTORRUNTIME` | Source for `OOMOL_CONNECT_RUNTIME_TOKEN`. |

Use three distinct, randomly generated values of at least 32 characters. The container rejects missing secrets and known placeholders. Store the encryption key separately from the database backup.

### Upgrade an existing Coolify deployment

1. Stop the existing service and back up its data volume. Keep a secure copy of its **current** encryption key. Record the old image digest and Compose settings for rollback.
2. Identify the exact volume in use. Set `OPEN_CONNECTOR_VOLUME_NAME` to that name in Coolify. Earlier versions used `openconnector-data` by default. Fresh installs use a name derived from the Compose project.
3. Grant UID/GID `1000:1000` ownership of the existing OpenConnector volume before redeploying. From the Docker host, with the service stopped, mount **that volume** in a temporary container and run the following. Replace the value with the verified existing volume name. Inspecting the volume first avoids creating an empty replacement.

   ```sh
   OPEN_CONNECTOR_VOLUME_NAME=openconnector-data
   docker volume inspect "$OPEN_CONNECTOR_VOLUME_NAME" >/dev/null &&
     docker run --rm --user 0 --cap-drop ALL --cap-add CHOWN --cap-add DAC_OVERRIDE \
       --mount "type=volume,src=${OPEN_CONNECTOR_VOLUME_NAME},dst=/data" \
       node:24.22.3-alpine@sha256:116b800c3754b440ee0aa3ed2f20f5bf3d99a554bfd9adeea09ea8017f6e85f5 \
       chown -R 1000:1000 /data
   ```

4. Preserve the current encryption key and set a separate bootstrap runtime token. If the previous instance used a known default key, rotate it with [the upstream key-rotation procedure](https://github.com/oomol-lab/open-connector/blob/v1.11.0/docs/configuration.md) while you still have the original key. Rotate any admin token that used a known default.
5. Before deployment, review workflows that use provider proxies and explicitly allow only the provider proxies they need. The new default blocks all provider proxies. Standard actions and MCP access still require authorization.
6. Redeploy. Verify `/health`, admin sign-in, runtime authentication, and an existing connection. If upgrading from a release older than `v1.11.0`, review upstream [provider migration notes](https://github.com/oomol-lab/open-connector/releases/tag/v1.11.0).

## Local Test

Copy `.env.example` to `.env`, then generate three separate values with `openssl rand -hex 32` and assign them to the three secret variables. Start the service with a loopback-only port:

```sh
docker compose -f docker-compose.yaml -f compose.local.yaml up --build
curl --fail http://localhost:3000/health
```

The console and API docs are at `http://localhost:3000` and `http://localhost:3000/docs`. Use your runtime token to call actions. Use a separate scoped token for each automation in production.

## Production Settings

| Variable | Recommended value |
| --- | --- |
| `OOMOL_CONNECT_ORIGIN` | Your final `https://...` Coolify URL. |
| `OOMOL_CONNECT_ENCRYPTION_KEY` | Required random secret. Preserve the existing value when upgrading. |
| `OOMOL_CONNECT_ADMIN_TOKEN` | Required random admin bearer token. |
| `OOMOL_CONNECT_RUNTIME_TOKEN` | Required separate bootstrap token for `/v1` and `/mcp`. Set scoped persistent tokens for agents in the console. |
| `OOMOL_CONNECT_ALLOWED_ACTIONS` | Restrict actions to those your workflows need. |
| `OOMOL_CONNECT_BLOCKED_ACTIONS` | Extra global denylist. |
| `OOMOL_CONNECT_ALLOWED_PROXIES` | Comma-separated provider names if a workflow needs proxies. |
| `OOMOL_CONNECT_BLOCKED_PROXIES` | Defaults to `*`. To allow named proxies, explicitly set this to an empty value and configure the allowlist. |
| `OOMOL_CONNECT_ALLOW_PRIVATE_NETWORK` | Defaults to `false`. |

When creating OAuth apps in providers such as GitHub, Google, Slack, Notion, HubSpot, or Microsoft, use:

```text
https://your-coolify-domain/oauth/callback
```

## Agent and MCP Usage

After deployment, create a runtime token from the Web Console **Access** tab. Agents and clients call OpenConnector with:

```text
Authorization: Bearer oct_...
```

Common agent entrypoints:

```text
https://your-coolify-domain/mcp
https://your-coolify-domain/v1/actions
https://your-coolify-domain/openapi.json
```

This makes the deployment discoverable by agent platforms and easy to explain in search results: self-hosted OpenConnector, private MCP server, AI connector gateway, OpenAPI action runtime, OAuth credential vault, secure tool calling, Coolify one-click app, and open-source Composio alternative.

## Upgrade Strategy

The Dockerfile verifies the SHA-256 of the source archive for upstream `v1.11.0` and pins the Node base image by digest. It applies `patches/upstream-dependencies.patch` before installing dependencies with `npm ci`. The runtime image contains the upstream license and notices.

For the next release, update the source revision and checksum, rebase or drop the dependency patch, and review the resolved lockfile with `npm audit --omit=dev`. Verify the image with a disposable data volume before upgrading an existing deployment.

## Repository Structure

```text
.
├── assets/
│   └── bmc_qr.png
├── .dockerignore
├── .env.example
├── Dockerfile
├── compose.local.yaml
├── docker/entrypoint.sh
├── patches/upstream-dependencies.patch
├── LICENSE
├── README.md
└── docker-compose.yaml
```

## Support & Donations

If this Coolify template saves you time, you can support the author:

<p align="center">
  <a href="https://www.buymeacoffee.com/genildof">
    <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" style="height:60px;width:217px;">
  </a>
</p>

<p align="center">
  <a href="https://buymeacoffee.com/genildof">
    <img src="assets/bmc_qr.png" alt="Buy Me A Coffee QR Code" width="180">
  </a>
</p>

## Credits

OpenConnector is created by OOMOL Lab. This repository is an independent deployment wrapper authored by Genildo Ferreira for Coolify-based self-hosting.

Provider names, trademarks, logos, service marks, and product names belong to their respective owners and are used only for identification and interoperability.
