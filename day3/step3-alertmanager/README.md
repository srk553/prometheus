# Step 3: Alertmanager Setup

## Overview

In this step, we'll set up Alertmanager - the component that handles alerts sent by Prometheus. Alertmanager takes care of deduplicating, grouping, and routing alerts to the correct receiver.

## What You'll Learn

- What Alertmanager does and why we need it
- Alertmanager configuration structure
- Routing trees and receivers
- Grouping and inhibition of alerts

## Why Alertmanager?

Prometheus sends alerts to Alertmanager, which then:
- **Deduplicates**: Prevents duplicate alerts from multiple Prometheus instances
- **Groups**: Combines related alerts into a single notification
- **Routes**: Sends alerts to different receivers based on labels
- **Silences**: Suppresses alerts for maintenance windows
- **Inhibits**: Prevents notification floods during outages

## Architecture

```
Prometheus ──► Alertmanager ──► Receivers
                    │
                    ├──► Email
                    ├──► Slack
                    ├──► PagerDuty
                    └──► Webhook (→ Mattermost)
```

## Alertmanager Configuration

### Global Settings

```yaml
global:
  resolve_timeout: 5m    # How long to wait before resolving an alert
  smtp_smarthost: ...    # Email settings
  slack_api_url: ...     # Slack webhook URL
```

### Route Configuration

```yaml
route:
  receiver: default       # Default receiver
  group_by: ['alertname'] # Group alerts by these labels
  group_wait: 10s         # Wait before sending first notification
  group_interval: 5m      # Wait before sending updates
  repeat_interval: 1h     # Minimum time before repeating
```

### Receivers

```yaml
receivers:
  - name: default
    email_configs:
      - to: 'alerts@example.com'
  - name: slack
    slack_configs:
      - channel: '#alerts'
```

## Configuration in This Step

We set up a basic Alertmanager with:
- A default receiver (placeholder)
- Proper routing configuration
- Grouping by alertname to prevent spam

**Note**: In this step, we only set up Alertmanager. In Step 5, we'll configure the actual webhook to Mattermost.

## File Structure

```
step3-alertmanager/
├── README.md                 # This file
├── docker compose.yml        # Docker compose with Alertmanager
├── alertmanager/
│   └── alertmanager.yml      # Alertmanager configuration
├── commands.sh               # Helper commands
└── verify.sh                 # Verification script
```

## Key Concepts

### Alert Lifecycle

1. **Inactive**: Alert condition not met
2. **Pending**: Condition met, but not for `for` duration yet
3. **Firing**: Condition met for required duration, sent to Alertmanager
4. **Resolved**: Condition no longer met

### Grouping

Alerts with the same `group_by` labels are combined:
```
InstanceDown (3)
  - server1:9090
  - server2:9090
  - server3:9090
```

### Routing

Alerts can be routed based on labels:
```yaml
routes:
  - match:
      severity: critical
    receiver: pagerduty
  - match:
      severity: warning
    receiver: slack
```

## Configuration Files Explained

### docker compose.yml

```yaml
version: "3.9"

services:
  prometheus:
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

  alertmanager:                           # NEW: Alertmanager service
    image: prom/alertmanager:latest       # Official Alertmanager Docker image
    container_name: alertmanager          # Container name for easy reference
    ports:
      - "9093:9093"                     # Alertmanager web UI on port 9093
    volumes:
      - ./alertmanager/alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro
                                          # Mount Alertmanager config file
    command:
      - "--config.file=/etc/alertmanager/alertmanager.yml"
                                          # Path to config inside container
      - "--storage.path=/alertmanager"    # Where Alertmanager stores its data
      - "--web.external-url=http://localhost:9093"
                                          # External URL for links in notifications
    networks:
      - monitoring
    restart: unless-stopped
    depends_on:                           # Start Prometheus first
      - prometheus

networks:
  monitoring:
    driver: bridge
```

**Line-by-line explanations:**

- `alertmanager:` - Define the Alertmanager service
- `image: prom/alertmanager:latest` - Use official Alertmanager image
- `container_name: alertmanager` - Name the container for easy management
- `"9093:9093"` - Map host port 9093 to container port 9093
  - Access Alertmanager UI at http://localhost:9093
- `./alertmanager/alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro` - Mount config
  - Your local config file → Container's expected location
  - `:ro` = read-only (Alertmanager reads but doesn't modify)
- `"--config.file=/etc/alertmanager/alertmanager.yml"` - Tell Alertmanager where config is
- `"--storage.path=/alertmanager"` - Directory for Alertmanager's internal data
  - Stores notification history, silences, etc.
- `"--web.external-url=http://localhost:9093"` - URL used in alert links
  - Makes links in notifications point to correct address
- `depends_on:` - Ensure Prometheus starts before Alertmanager
  - Docker Compose will start Prometheus first

### prometheus.yml

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

# Load alert rules from file
rule_files:
  - /etc/prometheus/alert-rules.yml

# Alertmanager configuration                    # NEW: Send alerts to Alertmanager
alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - alertmanager:9093                 # Alertmanager service name and port

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
    
  - job_name: 'alertmanager'                     # NEW: Monitor Alertmanager itself
    static_configs:
      - targets: ['alertmanager:9093']          # Use Docker service name
    
  - job_name: 'node-exporter'
    static_configs:
      - targets: ['node-exporter:9100']
```

**Line-by-line explanations:**

- `alerting:` - Configure where Prometheus sends firing alerts
- `alertmanagers:` - List of Alertmanager instances
- `static_configs:` - Static list of Alertmanager addresses
- `- targets:` - Array of Alertmanager endpoints
- `- alertmanager:9093` - Alertmanager service name (Docker DNS resolves this)
  - Uses Docker's internal networking (service name = hostname)
- `- job_name: 'alertmanager'` - New job to monitor Alertmanager's own metrics
- `- targets: ['alertmanager:9093']` - Scrape Alertmanager on its port
  - Good practice: monitor your monitoring tools!

### alertmanager.yml

```yaml
global:
  resolve_timeout: 5m                    # How long to wait before resolving an alert

route:                                  # Root routing configuration
  receiver: default                     # Default receiver if no routes match
  group_by: ['alertname', 'severity']  # Group alerts by these labels
  group_wait: 10s                       # Wait before sending first notification
  group_interval: 5m                    # Wait before sending updates
  repeat_interval: 1h                   # Minimum time before repeating

receivers:                              # Define where alerts are sent
  - name: default                       # Receiver name
    webhook_configs:                    # Webhook receiver configuration
      - url: 'http://localhost:5001/webhook'  # Webhook URL (placeholder)
        send_resolved: true             # Also send resolved notifications

inhibit_rules:                          # Suppress certain alerts
  - source_match:                       # If this alert is firing...
      severity: 'critical'
    target_match:                       # ...then suppress alerts matching this
      severity: 'warning'
    equal: ['alertname', 'instance']   # Only if these labels match
```

**Line-by-line explanations:**

- `global:` - Global settings for all alerts
- `resolve_timeout: 5m` - Wait 5 minutes before marking alert as resolved
  - Prevents flapping between resolved/firing states
- `route:` - Root routing tree (all alerts enter here)
- `receiver: default` - Default receiver if no other routes match
- `group_by: ['alertname', 'severity']` - Combine alerts with same labels
  - Prevents notification spam (e.g., "InstanceDown (5)" instead of 5 separate alerts)
- `group_wait: 10s` - Wait 10 seconds before sending first notification
  - Allows grouping multiple related alerts together
- `group_interval: 5m` - Wait 5 minutes before sending updates about same group
- `repeat_interval: 1h` - Minimum 1 hour before repeating same alert
- `receivers:` - Define notification destinations
- `- name: default` - Name this receiver "default"
- `webhook_configs:` - Configure webhook receiver
- `url: 'http://localhost:5001/webhook'` - Webhook endpoint (placeholder for now)
- `send_resolved: true` - Also notify when alert is resolved
- `inhibit_rules:` - Define alert suppression rules
- `source_match:` - Alert that triggers inhibition (critical alerts)
- `target_match:` - Alerts to suppress (warning alerts)
- `equal: ['alertname', 'instance']` - Only suppress if same alertname AND instance
  - Example: If "InstanceDown critical" fires, suppress "InstanceDown warning"

## Next Steps

In Step 4, we'll add Mattermost to receive alerts, and in Step 5, we'll connect Alertmanager to Mattermost via webhook.

## Commands

### Start All Services
```bash
docker compose up -d
```

### Check Alertmanager Logs
```bash
docker compose logs -f alertmanager
```

### Check Alertmanager Status
```bash
curl http://localhost:9093/api/v2/status | python3 -m json.tool
```

### Reload Alertmanager Configuration
```bash
curl -X POST http://localhost:9093/-/reload
```

### Verify Prometheus → Alertmanager Connection
```bash
docker exec prometheus wget -qO- http://alertmanager:9093/-/healthy
```

### List Active Alerts in Alertmanager
```bash
curl http://localhost:9093/api/v2/alerts | python3 -m json.tool
```

### Validate Alertmanager Configuration
```bash
docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml
```

### Send Test Alert to Alertmanager
```bash
curl -X POST http://localhost:9093/api/v2/alerts \
  -H 'Content-Type: application/json' \
  -d '[{"labels":{"alertname":"TestManual","severity":"info"},"annotations":{"summary":"Manual test"}}]'
```

### Stop All Services
```bash
docker compose down
```

### Verify Setup
```bash
./verify.sh
```

## References

- Alertmanager Docs: https://prometheus.io/docs/alerting/latest/alertmanager/
- Configuration: https://prometheus.io/docs/alerting/latest/configuration/
