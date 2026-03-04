# Step 2c: Application Alerts - Error Rate and Latency

## Overview

In this final sub-step, you'll create sophisticated alerts using counters and histograms. These alerts monitor application performance: error rates, request latency, and disk space predictions.

## What You'll Learn

- Using `rate()` with counters (from Day 3 Section 4)
- Using `histogram_quantile()` (from Day 3 Section 7)
- Using `predict_linear()` (from Day 3 Section 5)
- Multi-metric expressions
- Advanced PromQL for real-world scenarios

## Prerequisites

- ✅ Completed Step 2a (TestAlert working)
- ✅ Completed Step 2b (Resource alerts working)
- ✅ Understand gauge alerts
- ✅ Familiar with Day 3 histogram concepts

## The Alerts We'll Create

### 1. HighErrorRate
Monitors HTTP 5xx errors using `rate()` on counters.

### 2. HighLatency
Monitors P99 latency using `histogram_quantile()`.

### 3. DiskWillFillIn4Hours
Predicts disk fill using `predict_linear()`.

### 4. InstanceDown
Simple availability check using `up` metric.

## PromQL from Day 3

**Error Rate (from Day 3 Counters section):**
```promql
rate(http_requests_total{status=~"5.."}[5m])
```

**P99 Latency (from Day 3 Histograms section):**
```promql
histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m])))
```

**Disk Prediction (from Day 3 Gauges section):**
```promql
predict_linear(node_filesystem_free_bytes[1h], 4 * 3600)
```

## Configuration File

### alert-rules.yml

```yaml
groups:
  # Group 1: Demo alerts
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

  # Group 2: Resource alerts
  - name: resource-alerts
    rules:
      - alert: HighCPUUsage
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
        for: 2m
        labels:
          severity: warning
        annotations:
          summary: "High CPU usage detected"
          description: "CPU usage is above 80% for more than 2 minutes"

      - alert: CriticalHighCPU
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 95
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Critical CPU usage"
          description: "CPU usage is above 95% for more than 1 minute"

      - alert: LowMemory
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 85
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Low memory available"
          description: "Memory usage is above 85% for more than 5 minutes"

      - alert: CriticalLowMemory
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 95
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Critical memory usage"
          description: "Memory usage is above 95% for more than 2 minutes"

  # Group 3: Application monitoring alerts
  - name: application-alerts
    rules:
      # Error Rate Alert - Using rate() on counter
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.1
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "High error rate detected"
          description: "Error rate is above 0.1 errors per second"

      # Latency Alert - Using histogram_quantile()
      - alert: HighLatency
        expr: histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m]))) > 0.5
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High P99 latency"
          description: "P99 latency is above 500ms for more than 5 minutes"

      # Disk Prediction Alert - Using predict_linear()
      - alert: DiskWillFillIn4Hours
        expr: predict_linear(node_filesystem_free_bytes[1h], 4 * 3600) < 0
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Disk will be full soon"
          description: "Based on current trend, disk will be full in 4 hours"

      # Service Availability Alert
      - alert: InstanceDown
        expr: up == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "Instance {{ $labels.instance }} is down"
          description: "The instance {{ $labels.instance }} of job {{ $labels.job }} has been down for more than 1 minute"
```

## Line-by-Line Explanations

### HighErrorRate Alert

**Expression:**
```promql
rate(http_requests_total{status=~"5.."}[5m]) > 0.1
```

**Breakdown:**
- `http_requests_total` - Counter tracking HTTP requests (usually from application)
- `{status=~"5.."}` - Regex matcher for 5xx status codes
  - `=~` means "matches regex"
  - `"5.."` matches 500, 501, 502, 503, etc.
- `rate(...[5m])` - Calculate per-second rate over 5 minutes
  - Required for counters (they only go up)
  - Handles counter resets
- `> 0.1` - Threshold: more than 0.1 errors per second
  - = 6 errors per minute
  - = 360 errors per hour

**Why counters need rate():**
- Counters only increase (or reset to 0)
- Raw value is meaningless (always growing)
- `rate()` shows the speed of increase
- Essential for meaningful thresholds

### HighLatency Alert

**Expression:**
```promql
histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m]))) > 0.5
```

**Breakdown:**
- `http_request_duration_seconds_bucket` - Histogram buckets from your app
  - Tracks request duration in predefined buckets
  - Example buckets: 0.1s, 0.5s, 1s, 2s, 5s, +Inf
- `rate(...[5m])` - Rate of requests falling into each bucket
- `sum by (le) (...)` - Aggregate across all instances
  - `le` = "less than or equal to" (bucket boundary)
  - Required before histogram_quantile()
- `histogram_quantile(0.99, ...)` - Calculate 99th percentile
  - 0.99 = P99 (99% of requests are faster than this)
  - Could use 0.95 for P95, 0.50 for median
- `> 0.5` - Threshold: 500ms
  - P99 latency above 500ms is concerning

**Understanding Histograms:**
- Histograms track distributions, not just averages
- Buckets are cumulative (le="1.0" includes all requests < 1s)
- `histogram_quantile()` interpolates between buckets
- More accurate than averages for tail latency

### DiskWillFillIn4Hours Alert

**Expression:**
```promql
predict_linear(node_filesystem_free_bytes[1h], 4 * 3600) < 0
```

**Breakdown:**
- `node_filesystem_free_bytes` - Gauge showing free disk space
- `[1h]` - Look at trend over last hour
- `predict_linear(..., 4 * 3600)` - Predict value in 4 hours
  - `4 * 3600` = 4 hours in seconds (14400)
  - Uses linear regression on the trend
  - `predict_linear([range], seconds_into_future)`
- `< 0` - Will free space be negative (full disk)?

**How Prediction Works:**
1. Collects free space samples over 1 hour
2. Calculates trend line (linear regression)
3. Extends trend 4 hours into future
4. If result < 0, disk will be full

**Limitations:**
- Assumes linear trend (may not be accurate)
- Only looks at 1 hour window
- Sudden changes won't be predicted

### InstanceDown Alert

**Expression:**
```promql
up == 0
```

**Breakdown:**
- `up` - Built-in metric (1 = target reachable, 0 = unreachable)
- Prometheus creates this automatically for all scrape targets
- `== 0` - Target is down

**Template Variables:**
- `{{ $labels.instance }}` - Instance name in alert annotation
- `{{ $labels.job }}` - Job name in alert annotation
- These are replaced with actual values when alert fires

## Commands

### Copy Complete alert-rules.yml
```bash
# From step2-alert-rules directory
cp step2c-application-alerts/prometheus/alert-rules.yml prometheus/alert-rules.yml
```

### Start/Restart Prometheus
```bash
docker compose up -d
# Or:
docker compose restart prometheus
```

### Reload Configuration
```bash
curl -X POST http://localhost:9090/-/reload
```

### View All Rules
```bash
curl http://localhost:9090/api/v1/rules | python3 -m json.tool
```

### Test Expressions

**Test Error Rate Query:**
```bash
# Check if you have HTTP metrics
curl 'http://localhost:9090/api/v1/query?query=http_requests_total'

# Test error rate (may return no data if no errors)
curl 'http://localhost:9090/api/v1/query?query=rate(http_requests_total{status%3D~"5.."}[5m])'
```

**Test Histogram Query:**
```bash
# Check if you have latency metrics
curl 'http://localhost:9090/api/v1/query?query=http_request_duration_seconds_bucket'
```

**Test Disk Prediction:**
```bash
curl 'http://localhost:9090/api/v1/query?query=predict_linear(node_filesystem_free_bytes[1h],+4*3600)'
```

**Test Instance Up:**
```bash
curl 'http://localhost:9090/api/v1/query?query=up'
```

## What You Should See

1. **Rules Page**: http://localhost:9090/rules
   - Three groups: demo-alerts, resource-alerts, application-alerts
   - 10 total rules

2. **Alerts Page**: http://localhost:9090/alerts
   - TestAlert: firing
   - Others: inactive (until conditions are met)

3. **For Testing:**
   - Application alerts may show "no data" until you have application metrics
   - InstanceDown fires if you stop node-exporter

## Testing Each Alert Type

### Test InstanceDown
```bash
# Stop node-exporter container
docker stop node-exporter

# Wait 1 minute, check alerts
curl http://localhost:9090/api/v1/alerts

# Start it back
docker start node-exporter
```

### Test Error Rate (requires app metrics)
```bash
# If you have an application generating metrics:
# Generate some 500 errors
for i in {1..100}; do
  curl http://your-app/error-endpoint
done
```

### Test Disk Prediction (create large files)
```bash
# Create a large file to consume disk quickly
dd if=/dev/zero of=/tmp/testfile bs=1M count=10000

# Wait 10 minutes, check prediction
```

## Understanding Alert Types Summary

| Alert Type | Metric Type | Key Function | Use Case |
|------------|-------------|--------------|----------|
| TestAlert | Constant | `vector(1)` | Testing pipeline |
| HighCPUUsage | Counter | `rate()` | Resource monitoring |
| LowMemory | Gauge | Direct value | Resource monitoring |
| HighErrorRate | Counter | `rate()` | Application health |
| HighLatency | Histogram | `histogram_quantile()` | Performance |
| DiskWillFillIn4Hours | Gauge | `predict_linear()` | Capacity planning |
| InstanceDown | Gauge (built-in) | `up == 0` | Availability |

## Metric Type Cheat Sheet

**Counters (only go up):**
- `http_requests_total`
- `node_cpu_seconds_total`
- `node_network_receive_bytes_total`
- Use with: `rate()`, `increase()`

**Gauges (go up and down):**
- `node_memory_MemAvailable_bytes`
- `node_filesystem_free_bytes`
- `up`
- Use with: Direct value, `predict_linear()`

**Histograms (distributions):**
- `http_request_duration_seconds_bucket`
- `http_response_size_bytes_bucket`
- Use with: `histogram_quantile()`, `rate()`

## Common Mistakes

### 1. Using rate() on gauges
```promql
# WRONG - rate() is for counters only
rate(node_memory_MemAvailable_bytes[5m])

# CORRECT - use direct value or delta()
node_memory_MemAvailable_bytes
delta(node_memory_MemAvailable_bytes[5m])
```

### 2. Forgetting to aggregate histograms
```promql
# WRONG - won't work
histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))

# CORRECT - must aggregate by le
histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m])))
```

### 3. Wrong regex syntax
```promql
# WRONG - single equals
http_requests_total{status="5.."}

# CORRECT - regex match
http_requests_total{status=~"5.."}
```

## Validation

```bash
# Check all rules syntax
docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml

# Check specific expressions in Prometheus UI
# http://localhost:9090/graph
```

## Next Steps

You've completed all alert rules! Next:
1. **Step 3**: Set up Alertmanager to route these alerts
2. **Step 4**: Deploy Mattermost to receive notifications
3. **Step 5**: Connect Alertmanager to Mattermost
4. **Step 6**: Test the complete pipeline

## Congratulations! 🎉

You now have a complete set of production-ready alerts:
- ✅ Basic test alert
- ✅ Resource monitoring (CPU, memory)
- ✅ Application monitoring (errors, latency)
- ✅ Capacity planning (disk prediction)
- ✅ Service availability

These cover the most common monitoring scenarios!

## References

- Day 3 Slides: Sections 4 (Counters), 5 (Gauges), 7 (Histograms)
- rate() function: https://prometheus.io/docs/prometheus/latest/querying/functions/#rate
- histogram_quantile(): https://prometheus.io/docs/prometheus/latest/querying/functions/#histogram_quantile
- predict_linear(): https://prometheus.io/docs/prometheus/latest/querying/functions/#predict_linear
