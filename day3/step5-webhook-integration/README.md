# Step 5: Webhook Integration

## Overview

In this step, we'll connect Alertmanager to Mattermost by configuring the webhook URL. This completes the alerting pipeline: Prometheus detects issues → Alertmanager routes alerts → Mattermost displays notifications.

## What You'll Learn

- How to configure webhook receivers in Alertmanager
- Message formatting and templates
- Testing the complete alert flow
- Troubleshooting webhook issues

## Prerequisites

Before starting, you need:
- ✅ Step 1-4 completed
- ✅ Mattermost running and accessible
- ✅ Incoming webhook URL from Mattermost
  - Format: `http://localhost:8065/hooks/YOUR_WEBHOOK_ID`

## Webhook URL

From Step 4, you should have a webhook URL that looks like:
```
http://localhost:8065/hooks/abcd1234xyz789
```

You'll need to replace `YOUR_WEBHOOK_ID` in the configuration with your actual ID.

## Configuration Changes

### 1. Update alertmanager.yml

Replace the placeholder webhook URL with your actual Mattermost webhook URL.

### 2. Configure Message Formatting (Optional)

Mattermost webhook messages can be formatted with:
- **title**: Alert title
- **text**: Alert body with details
- **attachments**: Rich formatting with colors

### Basic Format

```yaml
receivers:
  - name: mattermost
    webhook_configs:
      - url: 'http://localhost:8065/hooks/YOUR_WEBHOOK_ID'
        send_resolved: true
        title: '{{ .Status | toUpper }}: {{ .CommonAnnotations.summary }}'
        text: |
          **Alert:** {{ .CommonLabels.alertname }}
          **Severity:** {{ .CommonLabels.severity }}
          **Description:** {{ .CommonAnnotations.description }}
```

### Enhanced Format (Recommended)

Better formatting with conditional colors:
- 🔴 Red for critical alerts
- 🟡 Yellow for warnings
- 🟢 Green for resolved alerts

## How Alert Data Flows

```
1. Prometheus evaluates rule
   └─► Condition met? ──► Alert fires

2. Alert sent to Alertmanager
   └─► Grouped by alertname, severity

3. Alertmanager routes to receiver
   └─► Webhook receiver selected

4. Webhook sends POST to Mattermost
   └─► JSON payload with alert data

5. Mattermost displays in channel
   └─► Team sees notification
```

## Alert Message Template Variables

### Common Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `.Status` | Alert state (firing/resolved) | `firing` |
| `.CommonLabels.alertname` | Alert name | `HighCPUUsage` |
| `.CommonLabels.severity` | Severity level | `critical` |
| `.CommonAnnotations.summary` | Short summary | "High CPU usage detected" |
| `.CommonAnnotations.description` | Full description | "CPU usage is above 80%..." |
| `.StartsAt` | When alert started | `2026-03-02T10:15:30Z` |

### Using Labels and Annotations

From Step 2, our alerts have:
```yaml
labels:
  severity: critical
annotations:
  summary: "High CPU usage detected"
  description: "CPU usage is above 80%..."
```

These become:
- `{{ .CommonLabels.severity }}` → `critical`
- `{{ .CommonAnnotations.summary }}` → `High CPU usage detected`

## File Structure

```
step5-webhook-integration/
├── README.md                 # This file
├── docker compose.yml        # Complete stack
├── alertmanager/
│   └── alertmanager.yml      # Updated with webhook config
├── commands.sh               # Helper commands
└── verify.sh                 # Verification script
```

## Configuration Steps

1. **Edit alertmanager.yml**: Replace `YOUR_WEBHOOK_ID` with actual ID
2. **Restart Alertmanager**: `docker compose restart alertmanager`
3. **Verify connection**: Check Alertmanager UI
4. **Test alert**: Trigger TestAlert and check Mattermost

## Webhook Payload Example

What Alertmanager sends to Mattermost:
```json
{
  "version": "4",
  "groupKey": "{alertname=\"TestAlert\"}",
  "status": "firing",
  "receiver": "mattermost",
  "alerts": [
    {
      "status": "firing",
      "labels": {
        "alertname": "TestAlert",
        "severity": "critical"
      },
      "annotations": {
        "summary": "Test alert is firing",
        "description": "This alert confirms the alerting pipeline..."
      },
      "startsAt": "2026-03-02T10:15:30Z"
    }
  ]
}
```

## Next Steps

In Step 6, we'll test the complete end-to-end flow and create additional test scenarios.

## Troubleshooting

### Alerts not appearing in Mattermost

1. **Check webhook URL**: Verify it matches exactly
2. **Check Alertmanager logs**: `docker compose logs alertmanager`
3. **Test webhook manually**: Use commands.sh test-webhook
4. **Verify network**: Can Alertmanager reach Mattermost?

### Formatting issues

1. **Check template syntax**: Ensure quotes match
2. **Use simple format first**: Then add complexity
3. **Check Mattermost logs**: `docker compose logs mattermost`

## Configuration Files Explained

### docker compose.yml

Same as Step 4 (includes Prometheus, Alertmanager, Mattermost, and PostgreSQL).
The key difference is in the Alertmanager configuration (see below).

### alertmanager.yml

```yaml
global:
  resolve_timeout: 5m

route:
  receiver: mattermost                    # CHANGED: Now uses 'mattermost' receiver
  group_by: ['alertname', 'severity']
  group_wait: 10s
  group_interval: 5m
  repeat_interval: 1h

receivers:
  - name: mattermost                      # CHANGED: Receiver name changed to 'mattermost'
    webhook_configs:
      - url: 'http://mattermost:8065/hooks/YOUR_WEBHOOK_ID'
                                          # CRITICAL: Replace YOUR_WEBHOOK_ID!
        send_resolved: true               # Send notification when alert resolves
        # Optional template customization:
        # title: '{{ .Status | toUpper }}: {{ .CommonAnnotations.summary }}'
        # text: |
        #   **Alert:** {{ .CommonLabels.alertname }}
        #   **Severity:** {{ .CommonLabels.severity }}

inhibit_rules:
  - source_match:
      severity: 'critical'
    target_match:
      severity: 'warning'
    equal: ['alertname', 'instance']
```

**Line-by-line explanations:**

**Key Changes from Step 3:**

- `receiver: mattermost` - Changed from 'default' to 'mattermost'
  - Now routes all alerts to the mattermost receiver
- `- name: mattermost` - Name this receiver 'mattermost' (matches route.receiver)
- `url: 'http://mattermost:8065/hooks/YOUR_WEBHOOK_ID'` - Mattermost webhook URL
  - `http://mattermost:8065` - Use Docker service name (not localhost!)
    - Inside Docker network, 'mattermost' resolves to the Mattermost container
    - Using 'localhost' wouldn't work because Alertmanager is in a different container
  - `/hooks/` - Mattermost webhook endpoint path
  - `YOUR_WEBHOOK_ID` - **MUST BE REPLACED** with your actual webhook ID from Step 4
    - Get this from Mattermost: Menu → Integrations → Incoming Webhooks
    - Example: `http://mattermost:8065/hooks/abcd1234xyz789`
- `send_resolved: true` - Send notification when alert is resolved
  - Without this, you only get "firing" notifications
  - With this, you also get "resolved" notifications when issue is fixed

**⚠️ IMPORTANT: Use Slack-Compatible Webhook!**

Regular Mattermost webhooks expect `{"text": "message"}` format, but Alertmanager sends Slack-compatible payloads. When creating the webhook in Mattermost:

1. Menu → Integrations → Incoming Webhooks
2. Click "Add Incoming Webhook"
3. **Enable "Slack-compatible webhook" option** ← Critical!
4. Select the channel (e.g., #alerts)
5. Save and copy the webhook URL

**Optional Template Variables:**

- `title:` - Custom title for the notification
  - `'{{ .Status | toUpper }}'` - Alert status (firing/resolved) in UPPERCASE
  - `'{{ .CommonAnnotations.summary }}'` - Summary from alert annotations
- `text:` - Body of the notification (multi-line with `|`)
  - `'{{ .CommonLabels.alertname }}'` - Name of the alert
  - `'{{ .CommonLabels.severity }}'` - Severity label
  - `'{{ .CommonLabels.instance }}'` - Instance that triggered alert
  - `'{{ .CommonAnnotations.description }}'` - Full description
  - `'{{ .StartsAt }}'` - When the alert started

**Why Use `mattermost:8065` instead of `localhost:8065`?**

- Each container has its own localhost
- `localhost:8065` in Alertmanager container = Alertmanager itself, not Mattermost
- `mattermost:8065` = Docker's internal DNS resolves to Mattermost container
- All services on the same Docker network can communicate using service names

## Commands

### IMPORTANT: Update Webhook URL First!
Edit `alertmanager/alertmanager.yml` and replace `YOUR_WEBHOOK_ID` with your actual webhook ID.

### Start All Services
```bash
docker compose up -d
```

### Restart Alertmanager (after config change)
```bash
docker compose restart alertmanager
```

### Reload Alertmanager Configuration
```bash
curl -X POST http://localhost:9093/-/reload
```

### Test Webhook Manually
```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"text":"🧪 Webhook integration test"}' \
  http://localhost:8065/hooks/YOUR_WEBHOOK_ID
```

### Send Test Alert to Alertmanager
```bash
curl -X POST http://localhost:9093/api/v1/alerts \
  -H 'Content-Type: application/json' \
  -d '[{
    "labels": {"alertname": "WebhookTest", "severity": "info"},
    "annotations": {
      "summary": "Testing Mattermost webhook integration",
      "description": "This is a test alert to verify the webhook is working"
    }
  }]'
```

### Check Alertmanager Logs for Webhook Errors
```bash
docker compose logs -f alertmanager | grep -i webhook
```

### Check Alertmanager Alerts Status
```bash
curl http://localhost:9093/api/v1/alerts | python3 -m json.tool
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

- Alertmanager Webhook Receiver: https://prometheus.io/docs/alerting/latest/configuration/#webhook_config
- Mattermost Webhooks: https://docs.mattermost.com/developer/webhooks-incoming.html
- Go Templates: https://golang.org/pkg/text/template/
