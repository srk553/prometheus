# Step 2a: Your First Alert - TestAlert

## Overview

This is the simplest possible alert - it always fires. This helps you verify that the alerting pipeline is working before creating complex alerts.

## What You'll Learn

- Basic alert rule syntax
- How to create an alert that always fires
- Verify the alerting pipeline is functional
- Understanding alert states (pending → firing)

## The TestAlert

This alert uses `vector(1)` which always returns 1 (true), so the alert condition is always met.

## Alert Rule Structure

```yaml
groups:
  - name: demo-alerts           # Group name
    rules:
      - alert: TestAlert        # Alert name
        expr: vector(1)         # PromQL expression (always true)
        for: 10s                # Wait 10 seconds before firing
        labels:                 # Metadata tags
          severity: critical
        annotations:            # Human-readable info
          summary: "Test alert is firing"
          description: "This confirms alerts are working"
```

## Configuration File

### alert-rules.yml

```yaml
groups:
  - name: demo-alerts
    rules:
      - alert: TestAlert
        expr: vector(1)
        for: 10s
        labels:
          severity: critical
        annotations:
          summary: "Test alert is firing"
          description: "This alert confirms the alerting pipeline is working correctly"
```

**Line-by-line explanations:**

- `groups:` - Start defining alert groups
- `- name: demo-alerts` - Name this group "demo-alerts"
- `rules:` - List of alert rules in this group
- `- alert: TestAlert` - Create an alert named "TestAlert"
  - This name appears in notifications and UIs
- `expr: vector(1)` - PromQL expression that evaluates to true
  - `vector(1)` creates a vector with value 1 (always true)
  - Since it's always true, this alert always fires
- `for: 10s` - Duration the condition must be true before firing
  - `s` = seconds
  - Prevents flapping (rapid on/off cycling)
  - Alert shows as "pending" for 10s, then "firing"
- `labels:` - Key-value pairs attached to the alert
  - Used for routing, grouping, and filtering
- `severity: critical` - Label indicating alert severity
  - Common values: critical, warning, info
- `annotations:` - Human-readable text displayed in notifications
- `summary:` - Short one-line description
- `description:` - Detailed explanation

## Commands

### Copy this alert-rules.yml to your Prometheus config
```bash
# From step2-alert-rules directory
cp step2a-test-alert/prometheus/alert-rules.yml prometheus/alert-rules.yml
```

### Start Prometheus
```bash
docker compose up -d
```

### Check if the rule is loaded
```bash
curl http://localhost:9090/api/v1/rules | python3 -m json.tool
```

### View alert status
```bash
curl http://localhost:9090/api/v1/alerts | python3 -m json.tool
```

### Check Prometheus UI
1. Open http://localhost:9090/rules
2. Look for "demo-alerts" group
3. Look for "TestAlert"
4. Wait 10 seconds for it to change from "pending" to "firing"

### Stop Prometheus
```bash
docker compose down
```

## What You Should See

1. **Rules Page**: http://localhost:9090/rules
   - Group: demo-alerts
   - Rule: TestAlert
   - State: OK (no errors)

2. **Alerts Page**: http://localhost:9090/alerts
   - Initially: State "pending" (yellow)
   - After 10s: State "firing" (red)

3. **Expression Browser**: http://localhost:9090/graph
   - Query: `vector(1)`
   - Result: Returns value 1

## How It Works

1. Prometheus evaluates `vector(1)` every 15 seconds (evaluation_interval)
2. Since it always returns 1 (true), the condition is met
3. Alert enters "pending" state for 10 seconds (`for: 10s`)
4. After 10 seconds, alert transitions to "firing" state
5. If Alertmanager is configured, Prometheus sends the alert

## Understanding Alert States

- **Inactive**: Expression is false (not the case here)
- **Pending**: Expression is true, but not for `for` duration yet
- **Firing**: Expression has been true for `for` duration

## Common Mistakes

1. **Missing `for` duration**: Alert fires immediately, may cause flapping
2. **Wrong indentation**: YAML is sensitive to spaces
3. **Forgot to reload**: After changing rules, reload config:
   ```bash
   curl -X POST http://localhost:9090/-/reload
   ```

## Validate Your Configuration

```bash
# Check syntax
docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml

# Should output: SUCCESS
```

## Next Step

Once you've verified this simple alert works, proceed to **Step 2b: Resource Alerts** where you'll create alerts for CPU and memory usage using real metrics from the node-exporter.

## Troubleshooting

### Alert not showing in rules page
- Check file is mounted correctly in docker compose.yml
- Verify YAML syntax (indentation, colons)
- Reload Prometheus configuration

### Alert stuck in pending
- Wait for `for` duration (10 seconds)
- Check Prometheus logs: `docker compose logs prometheus`

## References

- Alert Rules: https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/
- vector() function: https://prometheus.io/docs/prometheus/latest/querying/functions/#vector
