# Deploy Instonct on InstaBox (free microVM)

This deployment adapts Instonct to an InstaBox Linux microVM with Docker available to the
unprivileged account. It does **not** use `sudo`, host `apt`, or `systemd`.
The Telegram channel uses outbound long polling, so the basic bot needs no public inbound
port and no public webhook.

## Target layout

- Agent: Python 3.12 in an isolated container.
- Redis 7: separate container with AOF persistence.
- Agent state, browser cookies, local databases, exports and downloaded files: persistent
  Docker volume mounted at `/data`.
- Model: remote OpenAI-compatible API (Groq, OpenRouter, Cerebras, etc.). The 8 GiB VM
  is not intended to host a large local language model.
- Chromium and X11 utilities are installed for the remote-screen feature. Lightpanda is
  downloaded opportunistically for x86_64 builds; browser MCP tasks report unavailable
  if the upstream binary cannot be obtained.

## 1. Clone and prepare

Run these commands inside the InstaBox VM:

```sh
git clone https://github.com/ym2632600/Instonct.git
cd Instonct
git checkout feat/instabox-deployment
cd deploy/instabox
cp .env.example .env
chmod 600 .env
nano .env
```

Set at minimum:

- `TELEGRAM_TOKEN`: create a bot with Telegram's `@BotFather`.
- `LLM_API_KEY`: API key for your selected model provider.
- `LLM_BASE_URL` and `LLM_MODELS`: choose a model that supports tool calling.

Do not commit `.env`, paste credentials into issues, or expose them in logs.

## 2. Deploy

```sh
sh ./deploy.sh
docker compose -f compose.yaml ps
docker compose -f compose.yaml logs -f agent
```

The compose stack uses the Docker Compose plugin (`docker compose`), not the legacy
standalone `docker-compose` command. If the plugin is absent, install/enable it through
the InstaBox image or platform controls; this project does not attempt privileged host
package installation.

## 3. First Telegram connection

Open the bot in Telegram and send `/start` from the account that should own it. The
upstream first-run ownership rule applies: the first account to start the bot becomes
the owner. Then use:

- `/sante` — health checks.
- `/aide` — available commands.
- `/vitesse` — timing diagnostics.

## 4. Persistence and wake/sleep behavior

The Redis AOF and all agent files live in named Docker volumes. Do not run
`docker compose down -v`: the `-v` option deletes persistent data.

InstaBox can pause a machine after inactivity. A paused VM cannot run reminders,
mail polling, page watches, or scheduled tasks. Those tasks resume only after the VM
wakes and the agent process is running again. Docker restart policies help containers
restart when the Docker daemon starts, but they are **not** an external wake-up service.
Use an external scheduler or an InstaBox-supported wake trigger if reminders must fire
while the VM is paused. Do not assume a public HTTP request wakes the machine without
testing the platform's documented wake behavior and retry responses.

Avoid frequent health polling and repeated start/stop cycles: they consume the VM's
daily start allowance. Keep the Telegram bot running during active periods and let the
platform pause it when idle.

## 5. Resource profile

Compose limits Redis to 256 MiB and the agent to 3 GiB RAM / 3 CPUs, leaving headroom
for Docker and the guest OS inside the 8 GiB / 4-vCPU VM. Chromium can use substantial
memory on complex pages; close idle browser sessions and avoid running many browser
tasks concurrently.

The deployment intentionally does not run Ollama or another local LLM server. Use an
API provider and configure fallback providers with `LLM2_*` / `LLM3_*` if desired.

## 6. What is not enabled by default

- **WhatsApp webhook:** the basic stack does not publish a port. WhatsApp needs a public
  HTTPS webhook and its Meta credentials; configure that separately and expose only the
  webhook after validating InstaBox networking.
- **Remote desktop / noVNC:** the upstream screen-sharing flow expects a reachable
  Tailscale IP and host-level networking. The container includes Chromium and X11
  utilities, but this feature is not considered enabled until Tailscale routing and
  noVNC access are deliberately configured and tested.
- **Host administration, TV, audio and local-network tools:** these are designed for a
  home server and may not apply inside a cloud microVM.
- **Guaranteed scheduled execution during pause:** impossible from inside a paused VM.
  An external scheduler/wake trigger is required.

## 7. Operations

```sh
# Follow logs
docker compose -f compose.yaml logs -f --tail=200 agent

# Restart only the agent
docker compose -f compose.yaml restart agent

# Update code
git pull
docker compose -f compose.yaml up -d --build

# Stop without deleting data
docker compose -f compose.yaml down

# Check disk usage
docker system df
docker volume ls
```

The named volumes are the source of truth for Redis and agent state. Back them up
regularly with Docker volume backup procedures before upgrading or experimenting.
