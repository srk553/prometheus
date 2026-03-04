# Step 2b: Resource Alerts - CPU and Memory

## Overview

Now that you've verified the alerting pipeline works with TestAlert, let's create alerts based on actual system metrics. We'll monitor CPU and memory usage using gauges (metrics that go up and down).

## What You'll Learn

- Creating alerts with real PromQL queries
- Using gauge metrics (CPU, memory)
- Alert thresholds and severity levels
- Multiple alerts in one group
- Using `for` duration to prevent flapping

## Prerequisites

- ✅ Completed Step 2a (TestAlert working)
- ✅ Understand basic alert syntax

## The Alerts We'll Create

### 1. HighCPUUsage (Warning)
Triggers when CPU usage exceeds 80% for 2 minutes.

### 2. CriticalHighCPU (Critical)
Triggers when CPU usage exceeds 95% for 1 minute.

### 3. LowMemory (Warning)
Triggers when memory usage exceeds 85% for 5 minutes.

### 4. CriticalLowMemory (Critical)
Triggers when memory usage exceeds 95% for 2 minutes.

## PromQL from Day 3

These alerts use PromQL expressions from your Day 3 slides:

**CPU Query (from Day 3):**
```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

**Memory Query (from Day 3):**
```promql
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

**Important:** These queries require **node-exporter** to be running. It's included in the docker compose.yml for this step.

**If your query returns empty:**
1. Make sure node-exporter is running: `docker ps | grep node-exporter`
2. Check Prometheus targets: http://localhost:9090/targets
3. Wait 1-2 minutes for metrics to be collected
4. Look for `node_cpu_seconds_total` and `node_memory_*` metrics

## Configuration File

### alert-rules.yml

```yaml
groups:
  # Group 1: Demo alerts (keep TestAlert for verification)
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

  # Group 2: Resource monitoring alerts
  - name: resource-alerts
    rules:
      # High CPU Usage - Warning Level
      - alert: HighCPUUsage
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "High CPU usage detected"
          description: "CPU usage is above 80% for more than 2 minutes"

      # Critical CPU Usage - Critical Level
      - alert: CriticalHighCPU
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 95
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Critical CPU usage"
          description: "CPU usage is above 95% for more than 1 minute"

      # Low Memory - Warning Level
      - alert: LowMemory
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 85
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Low memory available"
          description: "Memory usage is above 85% for more than 5 minutes"

      # Critical Low Memory - Critical Level
      - alert: CriticalLowMemory
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 95
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Critical memory usage"
          description: "Memory usage is above 95% for more than 2 minutes"
```

## Line-by-Line Explanations

### CPU Alert Expressions

**Base Query:**
```promql
rate(node_cpu_seconds_total{mode="idle"}[5m])
```
- `node_cpu_seconds_total` - Counter tracking CPU time spent in different modes
- `{mode="idle"}` - Filter for only "idle" time (when CPU is not working)
- `rate(...[5m])` - Calculate rate of change over 5 minutes
  - Converts counter to per-second rate
  - Handles counter resets automatically

**Calculate Average Across Cores:**
```promql
avg by (instance) (rate(...))
```
- `avg by (instance)` - Average across all CPU cores
- Groups by instance (server name)
- Returns one value per server

**Convert to Usage Percentage:**
```promql
100 - (avg by (instance) (...) * 100) > 80
```
- `* 100` - Convert to percentage
- `100 - (...)` - Convert idle % to usage %
- `> 80` - Alert threshold (trigger when above 80%)

### Memory Alert Expressions

**Base Query:**
```promql
node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes
```
- `node_memory_MemAvailable_bytes` - Available memory (can be used by apps)
- `node_memory_MemTotal_bytes` - Total system memory
- Division gives fraction (0.0 to 1.0)

**Convert to Usage Percentage:**
```promql
(1 - (...)) * 100 > 85
```
- `1 - (...)` - Convert available % to used %
- `* 100` - Convert to percentage
- `> 85` - Alert threshold

### Alert Configuration

**Severity Levels:**
- `warning` - Problem detected, but not urgent (80% CPU, 85% memory)
- `critical` - Immediate attention needed (95% CPU, 95% memory)

**For Durations:**
- `for: 1m` - Fire after 1 minute (for critical issues)
- `for: 2m` - Fire after 2 minutes (standard)
- `for: 5m` - Fire after 5 minutes (for less urgent issues)
- Longer durations prevent false alarms from brief spikes

## Commands

### Copy this alert-rules.yml
```bash
# From step2-alert-rules directory
cp step2b-resource-alerts/prometheus/alert-rules.yml prometheus/alert-rules.yml
```

### Start All Services (Prometheus + node-exporter)
```bash
docker compose up -d
```
This starts both Prometheus and node-exporter (needed for CPU/memory metrics).

### Check Services are Running
```bash
docker ps
# Should show both prometheus and node-exporter containers
```

### Reload Configuration
```bash
curl -X POST http://localhost:9090/-/reload
```

### Test CPU Alert (generate load)
```bash
# Install stress if needed
sudo apt-get install stress  # Ubuntu/Debian
sudo yum install stress      # RHEL/CentOS

# Generate CPU load for 5 minutes
stress --cpu $(nproc) --timeout 300
```

### View Loaded Rules
```bash
curl http://localhost:9090/api/v1/rules | python3 -m json.tool
```

### Check Alert Status
```bash
curl http://localhost:9090/api/v1/alerts | python3 -m json.tool
```

### Test PromQL Queries
```bash
# Test CPU query
curl 'http://localhost:9090/api/v1/query?query=100+-(avg+by+(instance)+(rate(node_cpu_seconds_total{mode%3D%22idle%22}[5m]))+*+100)'

# Test Memory query
curl 'http://localhost:9090/api/v1/query?query=(1+-(node_memory_MemAvailable_bytes+%2F+node_memory_MemTotal_bytes))+*+100'
```

## What You Should See

1. **Rules Page**: http://localhost:9090/rules
   - Two groups: demo-alerts, resource-alerts
   - All rules showing "OK"

2. **Alerts Page**: http://localhost:9090/alerts
   - TestAlert: firing (red)
   - Resource alerts: inactive (green) - until you generate load

3. **After CPU Load**:
   - HighCPUUsage: pending → firing
   - CriticalHighCPU: pending → firing (if > 95%)

## Understanding the Flow

```
1. Prometheus scrapes node-exporter every 15s
   ↓
2. Evaluates alert expressions every 15s
   ↓
3. Expression returns true (CPU > 80%)
   ↓
4. Alert enters "pending" state
   ↓
5. After "for" duration (2m), transitions to "firing"
   ↓
6. Prometheus sends to Alertmanager (if configured)
```

## Why Two Severity Levels?

**Warning (80% CPU / 85% memory):**
- Early warning
- Time to investigate before it becomes critical
- May resolve on its own

**Critical (95% CPU / 95% memory):**
- Immediate action required
- System may become unresponsive
- Shorter `for` duration (faster notification)

## Testing Tips

1. **Test TestAlert first** - Verify pipeline works
2. **Check metrics exist** - Query node-exporter metrics in Prometheus
3. **Generate load gradually** - See alerts transition pending → firing
4. **Watch timestamps** - Note when alerts fire vs when condition started

## Common Issues

### "No data" in alert expression
- node-exporter not running or not scraped
- Check targets: http://localhost:9090/targets

### Alert never fires
- Threshold too high for your system
- Try lowering threshold for testing

### Alert fires immediately
- `for` duration too short
- Increase to prevent flapping

## Validation

```bash
# Check rule syntax
docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml

# Test expressions in Prometheus UI
# Go to http://localhost:9090/graph and paste the expr
```

## Next Step

Proceed to **Step 2c: Application Alerts** where you'll create alerts for:
- HTTP error rates (using counters and rate())
- Request latency (using histograms and histogram_quantile())
- Service availability (using up metric)

## References

- Day 3 Slides: Sections 4 (Counters), 5 (Gauges)
- CPU Query: From Day 3 "Practical Resource Queries"
- Memory Query: From Day 3 "Practical Resource Queries"
- node-exporter metrics: https://github.com/prometheus/node_exporter
