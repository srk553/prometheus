# Step 6: End-to-End Testing

## Overview

In this final step, we'll test the complete alerting pipeline from start to finish. You'll verify that alerts flow correctly from Prometheus through Alertmanager to Mattermost, and learn how to troubleshoot issues.

## What You'll Learn

- Testing the complete alert lifecycle
- Manually triggering test alerts
- Understanding alert states (pending → firing → resolved)
- Troubleshooting the alert pipeline
- Best practices for production alerting

## Complete Alert Flow

```
┌─────────────┐     ┌──────────────┐     ┌───────────┐     ┌───────────┐
│  Prometheus │────►│ Alertmanager │────►│  Webhook  │────►│ Mattermost│
│  (Detects)  │     │  (Routes)    │     │  (Sends)  │     │ (Displays)│
└─────────────┘     └──────────────┘     └───────────┘     └───────────┘
      │
      ├── Evaluates PromQL expressions
      ├── Compares to thresholds
      ├── Waits for 'for' duration
      └── Sends to Alertmanager
```

## Test Scenarios

### Scenario 1: Automatic Test Alert
The `TestAlert` from Step 2 fires automatically (expr: vector(1) always true).

### Scenario 2: Manual Alert Trigger
Send a manual alert to Alertmanager to test the webhook.

### Scenario 3: Simulated High CPU
Use a script to generate CPU load and trigger the HighCPUUsage alert.

## Alert States

1. **Inactive**: Condition not met
   - Example: CPU usage at 50%, threshold is 80%

2. **Pending**: Condition met, waiting for `for` duration
   - Example: CPU at 85%, waiting 2 minutes
   - Visible in Prometheus at: http://localhost:9090/alerts

3. **Firing**: Condition met for required duration, sent to Alertmanager
   - Example: CPU above 80% for 2+ minutes
   - Visible in:
     - Prometheus: Yellow state on alerts page
     - Alertmanager: http://localhost:9093
     - Mattermost: Alert notification

4. **Resolved**: Condition no longer met
   - Example: CPU dropped below 80%
   - Alertmanager sends resolved notification
   - Mattermost shows resolved message

## Testing Checklist

### Pre-Test Verification
- [ ] All containers running (`docker ps`)
- [ ] Prometheus accessible at http://localhost:9090
- [ ] Alertmanager accessible at http://localhost:9093
- [ ] Mattermost accessible at http://localhost:8065
- [ ] Webhook URL configured in Alertmanager

### Test 1: Verify TestAlert
1. Open Prometheus alerts page: http://localhost:9090/alerts
2. Look for `TestAlert`
3. State should progress: **Inactive** → **Pending** (10s) → **Firing**
4. Check Alertmanager: http://localhost:9093
5. Check Mattermost: Alert should appear in channel

### Test 2: Manual Alert
```bash
# Send manual test alert
curl -X POST http://localhost:9093/api/v1/alerts \
  -H 'Content-Type: application/json' \
  -d '[{
    "labels": {
      "alertname": "ManualTest",
      "severity": "info"
    },
    "annotations": {
      "summary": "Manual test alert",
      "description": "This was triggered manually"
    }
  }]'
```

### Test 3: Alert Resolution
1. Wait for alert to auto-resolve (if using manual test)
2. Or stop the condition causing the alert
3. Verify resolved notification in Mattermost

## What You'll See in Mattermost

### Firing Alert
```
🔥 [FIRING] TestAlert
Severity: critical

Summary:
Test alert is firing

Description:
This alert confirms the alerting pipeline is working correctly

Started At:
2026-03-02 10:15:30 UTC
```

### Resolved Alert
```
✅ [RESOLVED] TestAlert
Severity: critical

The alert is no longer firing.
```

## Troubleshooting Guide

### Issue: Alerts not appearing in Mattermost

**Check 1: Is Prometheus detecting the alert?**
```bash
# Check Prometheus alerts page
curl http://localhost:9090/api/v1/alerts
```
Expected: See your alert with state "firing"

**Check 2: Is Alertmanager receiving alerts?**
```bash
# Check Alertmanager alerts
curl http://localhost:9093/api/v1/alerts
```
Expected: Alert appears in the list

**Check 3: Is the webhook URL correct?**
```bash
# Test webhook directly
curl -X POST http://localhost:8065/hooks/YOUR_WEBHOOK_ID \
  -H 'Content-Type: application/json' \
  -d '{"text":"Test"}'
```
Expected: Message appears in Mattermost

**Check 4: Check logs**
```bash
# Alertmanager logs
docker compose logs alertmanager | grep -i error

# Mattermost logs
docker compose logs mattermost | grep -i webhook
```

### Issue: Wrong formatting

**Problem**: Alert text is garbled or has template errors

**Solution**: Check template syntax in alertmanager.yml:
- Ensure quotes match
- Use `{{ }}` for variables
- Escape special characters properly

### Issue: Delayed alerts

**Problem**: Alerts take too long to appear

**Possible causes**:
- `group_wait` setting (default 10s)
- `for` duration in alert rule
- Network latency

**Solutions**:
- Reduce `group_wait` for testing
- Use manual alerts for immediate testing

## Configuration

Step 6 doesn't have its own docker compose.yml - it reuses the complete setup from Step 5:

```
Step 6 uses configuration from:
└── step5-webhook-integration/
    ├── docker compose.yml           (Prometheus + Alertmanager + Mattermost + PostgreSQL)
    ├── alertmanager/
    │   └── alertmanager.yml         (Mattermost webhook configuration)
    ├── prometheus/
    │   ├── prometheus.yml           (Alerting configuration)
    │   └── alert-rules.yml          (Alert rules)
```

**Why no separate config?**
- Step 6 focuses on testing the complete pipeline
- All components are already configured in Step 5
- Tests the integration between Prometheus → Alertmanager → Mattermost

**Prerequisites:**
- ✅ Step 5 completed (webhook URL configured)
- ✅ All services running from step5 directory

## Commands

### Start All Services
```bash
# From step5-webhook-integration directory
cd ../step5-webhook-integration && docker compose up -d
```

### Run Full Verification
```bash
./verify.sh
```

### Send Manual Test Alert
```bash
curl -X POST http://localhost:9093/api/v1/alerts \
  -H 'Content-Type: application/json' \
  -d '[{
    "labels": {
      "alertname": "ManualE2ETest",
      "severity": "info",
      "test": "true"
    },
    "annotations": {
      "summary": "End-to-end test alert",
      "description": "This alert was triggered manually to test the complete pipeline"
    },
    "startsAt": "'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"
  }]'
```

### Check Prometheus Alerts
```bash
curl http://localhost:9090/api/v1/alerts | python3 -m json.tool
```

### Check Alertmanager Alerts
```bash
curl http://localhost:9093/api/v1/alerts | python3 -m json.tool
```

### Test Webhook
```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"text":"🧪 End-to-end webhook test"}' \
  http://localhost:8065/hooks/YOUR_WEBHOOK_ID
```

### Simulate CPU Load (to trigger HighCPUUsage alert)
```bash
# Using stress tool (if installed)
stress --cpu $(nproc) --timeout 60

# Alternative with Python
python3 -c "
import multiprocessing, time
def load(): 
    while True: pass
procs = [multiprocessing.Process(target=load) for _ in range(multiprocessing.cpu_count())]
for p in procs: p.start()
time.sleep(60)
for p in procs: p.terminate()
"
```

### View All Logs
```bash
cd ../step5-webhook-integration && docker compose logs -f
```

### Stop All Services
```bash
cd ../step5-webhook-integration && docker compose down
```

### Stop and Clean All Data (⚠️ Deletes everything!)
```bash
cd ../step5-webhook-integration && docker compose down -v
```

### Service URLs
- **Prometheus**: http://localhost:9090
- **Alertmanager**: http://localhost:9093
- **Mattermost**: http://localhost:8065

## Production Best Practices

### 1. Alert Design
- **Actionable**: Every alert should require action
- **Specific**: Include enough context in annotations
- **Severity levels**: Use warning/info/critical appropriately
- **Threshold tuning**: Not too sensitive, not too lenient

### 2. Configuration Management
- Store configs in version control (Git)
- Use environment variables for secrets (webhook URLs)
- Test config changes in staging first

### 3. Monitoring the Monitors
- Monitor Prometheus and Alertmanager themselves
- Set up meta-alerts (alerts about the alerting system)

### 4. Runbooks
- Document what each alert means
- Include troubleshooting steps
- Define escalation procedures

## Cleanup

When finished testing, you can:

1. **Stop all services** (preserves data):
   ```bash
   docker compose down
   ```

2. **Stop and remove all data**:
   ```bash
   docker compose down -v
   ```

3. **Remove containers**:
   ```bash
   docker rm -f prometheus alertmanager mattermost mattermost-db
   ```

## What You've Learned

Congratulations! You've successfully:
- ✅ Set up Prometheus monitoring
- ✅ Created alert rules using PromQL
- ✅ Configured Alertmanager for routing
- ✅ Integrated Mattermost for notifications
- ✅ Tested the complete alert pipeline

## Next Steps

- Explore more alert rules from Day 3 PromQL examples
- Add more receivers (email, Slack, PagerDuty)
- Set up silences for maintenance windows
- Implement alert grouping strategies
- Create dashboards in Grafana

## References

- Prometheus Alerting: https://prometheus.io/docs/alerting/latest/overview/
- Alertmanager: https://prometheus.io/docs/alerting/latest/alertmanager/
- Best Practices: https://prometheus.io/docs/practices/alerting/
