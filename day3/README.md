# Day 3 Labs: Alerts & Mattermost Integration

## Overview

Welcome to Day 3 of the Prometheus course! These labs will guide you through setting up a complete alerting pipeline: Prometheus detects issues, Alertmanager routes alerts, and Mattermost displays notifications.

## What You'll Build

```
Prometheus ──► Alertmanager ──► Mattermost
   │                │               │
   │                │               │
   Detects      Routes alerts   Displays
   issues       via webhooks    notifications
```

## Prerequisites

Before starting, ensure you have:
- Docker installed (https://docs.docker.com/get-docker/)
- Basic understanding of Docker commands
- Completion of Day 3 PromQL slides (counters, gauges, histograms)

## Lab Structure

Each step is self-contained in its own folder with all necessary files:

### Step 1: Prometheus Setup
- Start Prometheus monitoring server
- Learn about the /metrics endpoint
- Configure basic scraping
- **Files**: docker compose.yml, prometheus/prometheus.yml

### Step 2: Alert Rules with PromQL
- Create alert rules using PromQL expressions from Day 3
- TestAlert (always fires)
- HighCPUUsage (using rate() from Day 3)
- LowMemory (using gauge queries)
- HighLatency (using histogram_quantile())
- **Files**: alert-rules.yml with PromQL-based alerts

### Step 3: Alertmanager Setup
- Set up Alertmanager for routing alerts
- Configure grouping and inhibition
- Learn about alert lifecycle
- **Files**: alertmanager/alertmanager.yml

### Step 4: Mattermost Setup
- Deploy Mattermost messaging platform
- Create teams and channels
- Set up incoming webhooks
- **Files**: docker compose.yml with Mattermost + PostgreSQL

### Step 5: Webhook Integration
- Connect Alertmanager to Mattermost
- Configure webhook receiver
- Set up message formatting
- **Files**: Updated alertmanager.yml with webhook URL

### Step 6: End-to-End Testing
- Test the complete alert pipeline
- Verify alerts flow from Prometheus → Alertmanager → Mattermost
- Troubleshoot issues
- Cleanup instructions

## Each Step Contains

Every step folder includes:
- **README.md**: Detailed explanation of concepts and instructions
- **docker compose.yml**: Docker configuration for that step
- **Config files**: Prometheus/Alertmanager configuration files
- **commands.sh**: Helper script with common commands
- **verify.sh**: Verification script to check step completion

## Quick Start

### Option 1: Step-by-Step (Recommended for Learning)

```bash
# Go to step 1
cd step1-prometheus-setup

# Read the README
cat README.md

# Start the services
./commands.sh start

# Verify everything works
./verify.sh

# When ready, move to step 2
cd ../step2-alert-rules
# Repeat the process...
```

### Option 2: Jump to Complete Setup

If you're already familiar with the components:

```bash
# Go to step 5 (has all services configured)
cd step5-webhook-integration

# IMPORTANT: Edit alertmanager/alertmanager.yml first!
# Replace YOUR_WEBHOOK_ID with your actual webhook ID

# Start everything
docker compose up -d

# Then set up Mattermost webhook and test
cd ../step6-end-to-end-test
./commands.sh full-test
```

## Service URLs

Once services are running:

- **Prometheus**: http://localhost:9090
  - Query metrics and test PromQL
  - View alert rules: http://localhost:9090/rules
  - View active alerts: http://localhost:9090/alerts

- **Alertmanager**: http://localhost:9093
  - See alerts being routed
  - Check configuration status
  - View alert groups

- **Mattermost**: http://localhost:8065
  - Team messaging platform
  - Where alerts appear

## Typical Workflow

```bash
# 1. Start services
docker compose up -d

# 2. Wait for initialization (especially Mattermost - 1-2 minutes)

# 3. Verify with step's verify.sh script
./verify.sh

# 4. Test functionality (visit URLs, send test alerts)

# 5. Make changes to config files

# 6. Reload or restart services
# For Prometheus: curl -X POST http://localhost:9090/-/reload
# For Alertmanager: curl -X POST http://localhost:9093/-/reload
# Or: docker compose restart <service>

# 7. Move to next step when ready
```

## Troubleshooting

### Services Won't Start

Check if ports are available:
```bash
lsof -i :9090  # Prometheus
lsof -i :9093  # Alertmanager
lsof -i :8065  # Mattermost
```

### Mattermost Won't Initialize

Wait 1-2 minutes for first startup:
```bash
docker compose logs -f mattermost
# Look for: "Server is listening on :8065"
```

### Alerts Not Appearing

Check the pipeline:
1. Prometheus alerts: http://localhost:9090/alerts
2. Alertmanager: http://localhost:9093
3. Webhook URL configured correctly
4. Test webhook manually: `./commands.sh test-webhook <url>`

### Configuration Changes Not Applied

Reload configurations:
```bash
# Prometheus
curl -X POST http://localhost:9090/-/reload

# Alertmanager
curl -X POST http://localhost:9093/-/reload

# Or restart
docker compose restart <service>
```

## Integration with Day 3 Course Content

These labs build on Day 3 PromQL concepts:

- **Counters**: Used in `rate()` expressions for alert thresholds
- **Gauges**: Direct monitoring of CPU, memory, disk
- **Histograms**: Latency alerts with `histogram_quantile()`
- **Aggregations**: `by()`, `without()` for grouping alerts

See Day 3 slides for detailed PromQL explanations.

## Cleanup

To stop all services:
```bash
cd step5-webhook-integration  # or whichever step you're in
docker compose down
```

To remove all data (including Mattermost database):
```bash
docker compose down -v
```

## Next Steps

After completing these labs:
1. Explore more complex alert rules
2. Add multiple receivers (email, Slack, PagerDuty)
3. Set up silences for maintenance
4. Create Grafana dashboards
5. Deploy to production Kubernetes cluster

## Support

- Prometheus Docs: https://prometheus.io/docs/
- Alertmanager Docs: https://prometheus.io/docs/alerting/latest/alertmanager/
- Mattermost Docs: https://docs.mattermost.com/

## License

These labs are part of the Prometheus & Grafana course.
