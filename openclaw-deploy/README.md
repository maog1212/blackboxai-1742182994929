# OpenClaw One-Click Deploy (Mobile-Friendly)

Deploy your personal AI assistant with one command. Access from your phone.

## Quick Start

```bash
cd openclaw-deploy
chmod +x deploy.sh
./deploy.sh
```

The script will:
1. Install Docker (if not present)
2. Configure your environment
3. Run the OpenClaw onboarding wizard (select your AI model + API key)
4. Start all services

## Access

After deployment:

| Service | URL |
|---------|-----|
| Desktop Dashboard | `http://localhost:18789` |
| Mobile Web UI | `http://<your-ip>:3210` |

Open the Mobile Web UI link on your phone browser (same WiFi network).

## Commands

```bash
./deploy.sh              # Full setup (first time)
./deploy.sh --stop       # Stop services
./deploy.sh --restart    # Restart services
./deploy.sh --logs       # View logs
./deploy.sh --update     # Pull latest images and restart
./deploy.sh --skip-onboard  # Skip onboarding (if already configured)
```

## Manual Docker Setup

If you prefer to set things up manually:

```bash
# 1. Copy and edit environment config
cp .env.example .env
# Edit .env with your settings

# 2. Run onboarding
docker run --rm -it -v openclaw-data:/root/.openclaw \
  1186258278/openclaw-zh:latest openclaw onboard

# 3. Enable LAN access for mobile
docker run --rm -v openclaw-data:/root/.openclaw \
  1186258278/openclaw-zh:latest openclaw config set gateway.bind lan

# 4. Start services
docker compose up -d --build
```

## Mobile Access Tips

- Phone and server must be on the same WiFi network
- For remote access, consider using Tailscale or Cloudflare Tunnel
- The mobile UI password is set in `.env` as `PROXY_TOKEN`
- Add the page to your phone's home screen for app-like experience

## Cloud Deployment (China)

For cloud VPS deployment in China:
- **Aliyun**: Pre-built OpenClaw image available in Lightweight Server marketplace
- **Tencent Cloud**: Lighthouse one-click deployment available

## Security Notes

- Never expose the Gateway port (18789) directly to the public internet
- Use a strong `PROXY_TOKEN` password for mobile web access
- For remote access, use Tailscale, ZeroTier, or Cloudflare Tunnel
- Keep OpenClaw updated: `./deploy.sh --update`
