# Step 2: Creating Alert Rules with PromQL

## Overview

In this step, we'll create alert rules using PromQL expressions. Alerts allow Prometheus to notify you when certain conditions are met, such as high CPU usage or low memory.

**This step is broken into 3 sub-steps for gradual learning:**

## Sub-Step Structure

```
step2-alert-rules/
├── step2a-test-alert/              # Start here - Simplest alert
│   └── prometheus/alert-rules.yml   # Only TestAlert
├── step2b-resource-alerts/         # Then add - CPU & Memory
│   └── prometheus/alert-rules.yml   # TestAlert + CPU/Memory
├── step2c-application-alerts/      # Finally - Errors & Latency
│   └── prometheus/alert-rules.yml   # All alerts complete
└── prometheus/
    └── alert-rules.yml              # Copy sub-step files here
```

## Learning Path

### Step 2a: TestAlert (Start Here)
**File**: `step2a-test-alert/prometheus/alert-rules.yml`

Create a simple alert that always fires. This verifies your alerting pipeline works.

**What you'll learn:**
- Basic alert syntax
- Alert states (pending → firing)
- `vector(1)` - always true expression
- Labels and annotations

**Alert**: TestAlert (always fires)

---

### Step 2b: Resource Alerts
**File**: `step2b-resource-alerts/prometheus/alert-rules.yml`

Add alerts for CPU and memory using real system metrics.

**What you'll learn:**
- Gauge metrics (go up and down)
- CPU usage calculation with `rate()`
- Memory usage percentage
- Severity levels (warning vs critical)
- Different `for` durations

**Alerts**: 
- TestAlert (from 2a)
- HighCPUUsage / CriticalHighCPU
- LowMemory / CriticalLowMemory

---

### Step 2c: Application Alerts
**File**: `step2c-application-alerts/prometheus/alert-rules.yml`

Add sophisticated alerts for application performance.

**What you'll learn:**
- Counter metrics with `rate()`
- Histograms with `histogram_quantile()`
- P99 latency monitoring
- Error rate tracking
- Predictive alerting with `predict_linear()`
- Service availability with `up` metric

**Alerts**:
- All from 2a and 2b
- HighErrorRate
- HighLatency
- DiskWillFillIn4Hours
- InstanceDown

## How to Use This Step

1. **Read this README** for overview
2. **Go to step2a** and follow its README
3. **Progress to step2b** when 2a works
4. **Finish with step2c** for complete alert set
5. **Each sub-step has detailed line-by-line explanations**

## What You'll Learn (Overall)

- Alert rule syntax and structure
- Using PromQL expressions from Day 3 slides to create alerts
- Different types of alerts (counter-based, gauge-based, histogram-based)
- Testing and validating alert rules
- Building up from simple to complex alerts

## What You'll Learn

- Alert rule syntax and structure
- Using PromQL expressions from Day 3 slides to create alerts
- Different types of alerts (counter-based, gauge-based, histogram-based)
- Testing and validating alert rules

## Alert Rule Structure

```yaml
groups:
  - name: group_name
    rules:
      - alert: AlertName
        expr: PromQL_expression
        for: duration
        labels:
          severity: level
        annotations:
          summary: "Short description"
          description: "Detailed description"
```

### Key Components

- **alert**: Unique name for the alert
- **expr**: PromQL expression that triggers the alert when true
- **for**: How long the condition must be true before firing (prevents flapping)
- **labels**: Key-value pairs to categorize alerts (severity, team, etc.)
- **annotations**: Human-readable information about the alert

## PromQL Integration from Day 3

### Using rate() with Counters

From Day 2, we learned that counters only go up. To create meaningful alerts:

```promql
# Alert when request rate is too high
rate(http_requests_total[5m]) > 100

# Alert on error rate
rate(http_requests_total{status=~"5.."}[5m]) > 0.1
```

### Using Gauges

Gauges go up and down, perfect for resource monitoring:

```promql
# High CPU usage (from Day 3 slides)
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80

# Low memory
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 90
```

### Using histogram_quantile()

From Day 3 histograms section:

```promql
# High P99 latency
histogram_quantile(0.99, 
  sum by (le) (rate(http_request_duration_seconds_bucket[5m]))
) > 0.5
```

## Alert Rules in This Step

1. **TestAlert**: Always fires (for testing)
2. **HighCPUUsage**: Based on Day 3 CPU query
3. **LowMemory**: Based on Day 3 memory query
4. **HighErrorRate**: Using rate() on error counters
5. **HighLatency**: Using histogram_quantile() from Day 3

## File Structure

```
step2-alert-rules/
├── README.md                 # This file
├── docker compose.yml        # Docker compose with rules volume
├── prometheus/
│   ├── prometheus.yml        # Updated with rule_files
│   └── alert-rules.yml       # Alert rule definitions
├── commands.sh               # Helper commands
└── verify.sh                 # Verification script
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
      - ./prometheus/alert-rules.yml:/etc/prometheus/alert-rules.yml:ro  # NEW: Mount alert rules file
    command:
      - "--config.file=/etc/prometheus/prometheus.yml"
      - "--storage.tsdb.path=/prometheus"
      - "--web.console.libraries=/usr/share/prometheus/console_libraries"
      - "--web.console.templates=/usr/share/prometheus/consoles"
      - "--web.enable-lifecycle"
    networks:
      - monitoring
    restart: unless-stopped

networks:
  monitoring:
    driver: bridge
```

**Line-by-line explanations:**

- Same as Step 1, with additions:
- `./prometheus/alert-rules.yml:/etc/prometheus/alert-rules.yml:ro` - Mount the alert rules file
  - `./prometheus/alert-rules.yml` = your local rules file
  - `/etc/prometheus/alert-rules.yml` = where Prometheus looks for rules (must match path in prometheus.yml)
  - `:ro` = read-only mount (Prometheus only reads, doesn't modify)
- **NEW: node-exporter service** (added for Step 2b and 2c)
  - `image: prom/node-exporter:latest` - Official Node Exporter image
  - `ports: "9100:9100"` - Expose metrics endpoint on port 9100
  - `volumes:` - Mount host system directories for metrics collection
    - `/proc:/host/proc:ro` - Process information (CPU, memory stats)
    - `/sys:/host/sys:ro` - System information (hardware, kernel stats)
    - `/:/rootfs:ro` - Root filesystem (disk usage)
  - `:ro` = read-only (node-exporter only reads, doesn't modify host)
  - `command:` - Configure node-exporter to use mounted paths
    - `--path.procfs=/host/proc` - Where to find process info
    - `--path.sysfs=/host/sys` - Where to find system info
    - `--path.rootfs=/rootfs` - Where to find filesystem info
    - `--collector.filesystem.mount-points-exclude=` - Exclude system mount points

**What is node-exporter?**
Node Exporter is a Prometheus exporter that collects hardware and OS metrics from your system:
- CPU usage (user, system, idle time)
- Memory usage (total, free, available, cached)
- Disk usage and I/O
- Network statistics
- System load
- Temperature (if available)

These metrics are essential for the HighCPUUsage, LowMemory, and DiskWillFillIn4Hours alerts.

### prometheus.yml

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

# Load alert rules from file
rule_files:
  - /etc/prometheus/alert-rules.yml  # Path inside container where rules are mounted

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
    
  - job_name: 'node-exporter'  # NEW: Monitor node exporter for system metrics
    static_configs:
      - targets: ['node-exporter:9100']  # node-exporter service (will be added in later steps)
```

**Line-by-line explanations:**

- Same as Step 1, with additions:
- `rule_files:` - Tell Prometheus to load alert rules from external file(s)
- `- /etc/prometheus/alert-rules.yml` - Path to rules file inside container
  - Must match the path in docker compose volumes mount
- `- job_name: 'node-exporter'` - New job to collect system metrics (CPU, memory, disk)
- `- targets: ['node-exporter:9100']` - node-exporter runs on port 9100
  - Note: This will show as "down" until we add node-exporter in later steps

### alert-rules.yml

```yaml
groups:                                 # Groups organize related alerts together
  # Group: demo-alerts
  - name: demo-alerts                   # Group name (logical grouping)
    rules:                              # List of alert rules in this group
      # TestAlert: Always fires to verify alerting pipeline
      - alert: TestAlert                # Alert name (must be unique)
        expr: vector(1)                 # PromQL expression (always returns 1 = true)
        for: 10s                        # Must be true for 10 seconds before firing
        labels:                         # Key-value labels for categorizing
          severity: critical            # Label: severity level
        annotations:                    # Human-readable information
          summary: "Test alert is firing"
          description: "This alert confirms the alerting pipeline is working correctly"

  - name: resource-alerts               # Another group for resource monitoring
    rules:
      - alert: HighCPUUsage             # Alert name
        expr: 100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
                                          # PromQL: Calculate CPU %, alert if > 80%
        for: 2m                         # Must be high for 2 minutes
        labels:
          severity: warning             # Warning level (less urgent than critical)
        annotations:
          summary: "High CPU usage detected"
          description: "CPU usage is above 80% for more than 2 minutes"
```

**Line-by-line explanations:**

- `groups:` - Top-level array of alert groups (organizes rules logically)
- `- name: demo-alerts` - Name of this alert group
  - Groups help organize alerts (e.g., by service, team, or severity)
- `rules:` - Array of individual alert rules
- `- alert: TestAlert` - Name of this specific alert (appears in notifications)
- `expr: vector(1)` - PromQL expression that triggers the alert
  - `vector(1)` always returns 1 (true), so this alert always fires
  - Used for testing the alerting pipeline
- `for: 10s` - Duration the expression must be true before alert fires
  - Prevents flapping (alert going on/off rapidly)
  - `s` = seconds, `m` = minutes, `h` = hours
- `labels:` - Metadata attached to the alert (used for routing, grouping)
  - `severity: critical` - How serious is this alert?
  - Other common labels: team, service, environment, datacenter
- `annotations:` - Human-readable text (shown in notifications)
  - `summary` - Short description (one line)
  - `description` - Detailed explanation (can use templates like `{{ $labels.instance }}`)
- `expr: 100 - (avg by (instance) (rate(...))) > 80` - Complex PromQL for CPU usage
  - `rate(node_cpu_seconds_total{mode="idle"}[5m])` - Calculate rate of idle CPU over 5 minutes
  - `avg by (instance)` - Average across all cores, grouped by instance
  - `100 - (...)` - Convert idle % to usage %
  - `> 80` - Alert when CPU usage exceeds 80%

## Testing Alerts

After starting Prometheus:
1. Visit http://localhost:9090/rules to see loaded rules
2. Visit http://localhost:9090/alerts to see alert status
3. Use the expression browser to test your PromQL queries

## Commands

### Start Prometheus with Alert Rules
```bash
docker compose up -d
```

### Check Loaded Rules
```bash
curl http://localhost:9090/api/v1/rules | python3 -m json.tool
```

### View Alerts Status
```bash
curl http://localhost:9090/api/v1/alerts | python3 -m json.tool
```

### Reload Configuration
```bash
curl -X POST http://localhost:9090/-/reload
```

### Test PromQL Query
```bash
# Test TestAlert expression
curl 'http://localhost:9090/api/v1/query?query=vector(1)'

# Test CPU usage query  
curl 'http://localhost:9090/api/v1/query?query=100+-(avg+by+(instance)+(rate(node_cpu_seconds_total{mode%3D%22idle%22}[5m]))+*+100)'
```

### Validate Rule Syntax
```bash
docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml
```

### Stop Services
```bash
docker compose down
```

### Verify Setup
```bash
./verify.sh
```

## Next Steps

**Choose your path:**

### Option 1: Step-by-Step (Recommended for Learning)
1. Go to **step2a-test-alert/** and follow README.md
2. Then go to **step2b-resource-alerts/** and follow README.md  
3. Finally go to **step2c-application-alerts/** and follow README.md

### Option 2: Complete Setup (If you're comfortable)
- Copy `step2c-application-alerts/prometheus/alert-rules.yml` to `prometheus/alert-rules.yml`
- This gives you all 10 alerts at once

After completing Step 2 (all sub-steps), proceed to **Step 3: Alertmanager Setup**.

## References

- Day 3 Slides: Sections 4 (Counters), 5 (Gauges), 6 (Aggregations), 7 (Histograms)
- Prometheus Alerting: https://prometheus.io/docs/alerting/latest/overview/
