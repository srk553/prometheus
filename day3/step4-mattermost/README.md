# Step 4: Mattermost Setup

## Overview

In this step, we'll set up Mattermost - an open-source messaging platform where our alerts will be displayed. Mattermost will receive alert notifications via webhooks from Alertmanager.

## What You'll Learn

- What Mattermost is and how it works
- Running Mattermost in Docker
- Creating teams and channels
- Setting up incoming webhooks
- Understanding webhook URLs

## What is Mattermost?

Mattermost is an open-source messaging platform (like Slack or Microsoft Teams) that:
- Provides real-time team communication
- Supports channels, direct messages, and threads
- Allows integrations via webhooks and APIs
- Can be self-hosted for privacy and control

## Why Use Mattermost for Alerts?

- **Centralized notifications**: All alerts in one place
- **Team visibility**: Everyone can see system status
- **History**: Past alerts are searchable
- **Mobile apps**: Get alerts on your phone
- **Free and open-source**: No licensing costs

## Webhook Concept

A webhook is a way for one application to send real-time data to another:

```
Alertmanager ──► Webhook URL ──► Mattermost
     │                              │
     └── Sends POST request  ───────┘
            with alert data
```

### Webhook URL Format

```
http://<mattermost-server>:8065/hooks/<webhook-id>
```

Example:
```
http://localhost:8065/hooks/abcd1234xyz789
```

## Setup Process

### 1. Start Mattermost

Run the Docker container and wait for initialization (takes 1-2 minutes).

### 2. Initial Configuration

Access Mattermost at http://localhost:8065 and:
- Create an admin account
- Create a team (e.g., "DevOps")
- Create a channel for alerts (e.g., "#alerts")

### 3. Create Incoming Webhook

1. Click menu (≡) → Integrations
2. Select "Incoming Webhooks"
3. Click "Add Incoming Webhook"
4. Configure:
   - Title: "Prometheus Alerts"
   - Channel: Select your alerts channel
5. Copy the webhook URL

## File Structure

```
step4-mattermost/
├── README.md                 # This file
├── docker compose.yml        # Docker compose with all services
├── commands.sh               # Helper commands
└── verify.sh                 # Verification script
```

## Important Notes

- **First startup**: Mattermost takes 1-2 minutes to initialize
- **Data persistence**: Mattermost data is stored in Docker volumes
- **Webhook URL**: Save this URL - you'll need it in Step 5

## Webhook URL Location

After creating the webhook, you'll have a URL like:
```
http://localhost:8065/hooks/xxxxxxxxxxxxx
```

Breakdown:
- `http://localhost:8065` - Mattermost server address
- `/hooks/` - Webhook endpoint path
- `xxxxxxxxxxxxx` - Unique webhook identifier

## Next Steps

In Step 5, we'll:
1. Update Alertmanager configuration with the webhook URL
2. Configure message formatting
3. Test the complete flow

## Troubleshooting

### Mattermost won't start
- Check if port 8065 is available: `lsof -i :8065`
- Check logs: `docker compose logs mattermost`

### Can't access web UI
- Wait 1-2 minutes for initialization
- Check container is running: `docker ps | grep mattermost`

### Webhook not working
- Verify webhook URL is correct
- Check channel permissions
- Test with curl (see commands below)

## Configuration Files Explained

### docker compose.yml

```yaml
version: "3.9"

services:
  prometheus:                           # Same as previous steps
    image: prom/prometheus:latest
    container_name: prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./prometheus/alert-rules.yml:/etc/prometheus/alert-rules.yml:ro
    command:
      - "--config.file=/etc/prometheus/prometheus.yml"
      - "--storage.tsdb.path=/prometheus"
      - "--web.console.libraries=/usr/share/prometheus/console_libraries"
      - "--web.console.templates=/usr/share/prometheus/consoles"
      - "--web.enable-lifecycle"
    networks:
      - monitoring
    restart: unless-stopped

  alertmanager:                         # Same as previous steps
    image: prom/alertmanager:latest
    container_name: alertmanager
    ports:
      - "9093:9093"
    volumes:
      - ./alertmanager/alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro
    command:
      - "--config.file=/etc/alertmanager/alertmanager.yml"
      - "--storage.path=/alertmanager"
      - "--web.external-url=http://localhost:9093"
    networks:
      - monitoring
    restart: unless-stopped
    depends_on:
      - prometheus

  mattermost:                           # NEW: Mattermost messaging service
    image: mattermost/mattermost-team-edition:latest
    container_name: mattermost
    ports:
      - "8065:8065"                     # Mattermost web interface on port 8065
    environment:                        # Environment variables for configuration
      - MM_SERVICESETTINGS_SITEURL=http://localhost:8065
                                          # URL where Mattermost is accessible
      - MM_SQLSETTINGS_DRIVERNAME=postgres
                                          # Use PostgreSQL as database
      - MM_SQLSETTINGS_DATASOURCE=postgres://mmuser:mmuser-password@postgres:5432/mattermost?sslmode=disable&connect_timeout=10
                                          # Database connection string
      - MM_LOGSETTINGS_ENABLEFILE=false # Don't log to file (log to console)
      - MM_LOGSETTINGS_ENABLECONSOLE=true
                                          # Enable console logging
      - MM_LOGSETTINGS_CONSOLELEVEL=INFO
                                          # Log level (DEBUG, INFO, WARN, ERROR)
    networks:
      - monitoring
    restart: unless-stopped
    depends_on:                         # Start PostgreSQL first
      - postgres

  postgres:                             # NEW: PostgreSQL database for Mattermost
    image: postgres:15-alpine           # Official PostgreSQL image (Alpine Linux based)
    container_name: mattermost-db       # Container name
    environment:                        # Database configuration
      - POSTGRES_USER=mmuser            # Database username
      - POSTGRES_PASSWORD=mmuser-password
                                          # Database password
      - POSTGRES_DB=mattermost          # Database name
    volumes:
      - postgres_data:/var/lib/postgresql/data
                                          # Persist database data in named volume
    networks:
      - monitoring
    restart: unless-stopped

volumes:                                # NEW: Define named volumes
  postgres_data:                        # Volume name for PostgreSQL data

networks:
  monitoring:
    driver: bridge
```

**Line-by-line explanations:**

**Mattermost Service:**
- `mattermost:` - Define Mattermost messaging service
- `image: mattermost/mattermost-team-edition:latest` - Official Mattermost image (team edition = free)
- `container_name: mattermost` - Name for easy reference
- `"8065:8065"` - Mattermost web UI on port 8065
  - Access at http://localhost:8065
- `environment:` - Set configuration via environment variables
- `MM_SERVICESETTINGS_SITEURL=http://localhost:8065` - Tell Mattermost its own URL
  - Used for generating links in emails, webhooks, etc.
- `MM_SQLSETTINGS_DRIVERNAME=postgres` - Use PostgreSQL database driver
- `MM_SQLSETTINGS_DATASOURCE=postgres://mmuser:mmuser-password@postgres:5432/mattermost?sslmode=disable&connect_timeout=10`
  - Full database connection string
  - `postgres://` = PostgreSQL protocol
  - `mmuser:mmuser-password@` = username:password
  - `postgres:5432` = hostname (Docker service name):port
  - `/mattermost` = database name
  - `?sslmode=disable` = Don't use SSL (internal network)
  - `&connect_timeout=10` = Timeout after 10 seconds if can't connect
- `MM_LOGSETTINGS_ENABLEFILE=false` - Don't write logs to file (saves space)
- `MM_LOGSETTINGS_ENABLECONSOLE=true` - Write logs to container console (docker logs)
- `MM_LOGSETTINGS_CONSOLELEVEL=INFO` - Only log INFO level and above
- `depends_on:` - Ensure PostgreSQL starts before Mattermost

**PostgreSQL Service:**
- `postgres:` - Define PostgreSQL database service
- `image: postgres:15-alpine` - PostgreSQL version 15 on Alpine Linux (lightweight)
- `container_name: mattermost-db` - Container name
- `environment:` - Database configuration
- `POSTGRES_USER=mmuser` - Create user 'mmuser'
- `POSTGRES_PASSWORD=mmuser-password` - Set password for user
- `POSTGRES_DB=mattermost` - Create database named 'mattermost'
- `postgres_data:/var/lib/postgresql/data` - Use named volume for persistence
  - Data survives container restarts
  - Stored in Docker's volume storage

**Volumes:**
- `volumes:` - Define named volumes section
- `postgres_data:` - Create a volume named 'postgres_data'
  - Docker manages this volume automatically
  - Persists across container restarts

## Commands

### Start All Services (Prometheus + Alertmanager + Mattermost + PostgreSQL)
```bash
docker compose up -d
```

### Check Mattermost Logs
```bash
docker compose logs -f mattermost
```

### Check All Service Logs
```bash
docker compose logs -f
```

### Check Mattermost Health
```bash
curl http://localhost:8065/api/v4/system/ping
```

### Test Webhook (after creating webhook in UI)
```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"text":"🧪 Test message from command line"}' \
  http://localhost:8065/hooks/YOUR_WEBHOOK_ID
```

### Stop All Services
```bash
docker compose down
```

### Stop and Remove All Data (⚠️ Deletes Mattermost data!)
```bash
docker compose down -v
```

### Verify Setup
```bash
./verify.sh
```

## References

- Mattermost Docs: https://docs.mattermost.com/
- Webhooks Guide: https://docs.mattermost.com/developer/webhooks-incoming.html
