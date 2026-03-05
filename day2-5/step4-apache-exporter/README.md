# Step 4: Apache Exporter

## Overview

Apache Exporter exposes metrics from Apache's `mod_status` module. It provides worker states, request rates, and traffic statistics.

## Learning Objectives

- Query Apache worker states
- Query request rates
- Understand Apache-specific metrics

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Wait 30 seconds, then access:

- **Prometheus**: http://localhost:9090
- **Apache**: http://localhost:8080
- **Apache Exporter**: http://localhost:9117/metrics

---

## Apache Metrics Overview

The Apache Exporter scrapes Apache's `/server-status` endpoint which provides:

- Worker states (open, waiting, reading, writing)
- Requests per second
- Bytes per second
- CPU load
- Uptime

---

## Worker Metrics

### apache_workers

Current number of workers in each state.

```promql
# All worker states
apache_workers
```

States include:
- `open` - Open connections
- `waiting` - Idle workers
- `reading` - Reading request
- `writing` - Sending response

---

### Total Active Workers

```promql
# Sum of all workers
sum(apache_workers)
```

---

## Request Metrics

### apache_requests_per_second

Current requests per second.

```promql
# Requests per second
apache_requests_per_second
```

---

### apache_total_accesses

Total requests since start (counter).

```promql
# Total accesses
apache_total_accesses
```

---

### Request Rate from Counter

```promql
# Calculate rate
rate(apache_total_accesses[5m])
```

---

## Traffic Metrics

### apache_bytes_per_second

Bytes served per second.

```promql
# Bytes per second
apache_bytes_per_second
```

---

### Total Bytes Served

```promql
# Total bytes (if available)
apache_total_kbytes * 1024
```

---

## Server Metrics

### apache_uptime_seconds_total

Server uptime in seconds.

```promql
# Uptime in seconds
apache_uptime_seconds_total

# Uptime in days
apache_uptime_seconds_total / 86400
```

---

### apache_cpu_load

CPU load (as fraction of single CPU).

```promql
# CPU load
apache_cpu_load
```

---

## Connection Metrics

### apache_connections

Current connections.

```promql
# Current connections
apache_connections
```

---

### apache_busy_workers

Busy workers (actively handling requests).

```promql
# Busy workers
apache_busy_workers
```

---

### apache_idle_workers

Idle workers (waiting for requests).

```promql
# Idle workers
apache_idle_workers
```

---

## Common Queries

### Total Workers

```promql
# Sum of all workers
sum(apache_workers)
```

---

### Utilization Percentage

```promql
# Worker utilization
apache_busy_workers / (apache_busy_workers + apache_idle_workers) * 100
```

---

### Requests Rate

```promql
# From gauge
apache_requests_per_second

# From counter
rate(apache_total_accesses[5m])
```

---

### Traffic Rate

```promql
# Bytes per second
apache_bytes_per_second
```

---

## Generating Traffic

Generate some requests:

```bash
# Make requests to Apache
for i in {1..30}; do
  curl -s http://localhost:8080/ > /dev/null
  sleep 1
done
```

Then query:

```promql
apache_requests_per_second
```

---

## Practice Exercises

### Exercise 1: Worker States

Query worker states:

```promql
apache_workers
```

### Exercise 2: Request Rate

Query requests per second:

```promql
apache_requests_per_second
```

### Exercise 3: Traffic

Query bytes per second:

```promql
apache_bytes_per_second
```

### Exercise 4: Uptime

Query uptime:

```promql
apache_uptime_seconds_total
```

### Exercise 5: Worker Utilization

Query utilization:

```promql
apache_busy_workers / (apache_busy_workers + apache_idle_workers) * 100
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `apache_workers` | Gauge | Workers by state |
| `apache_requests_per_second` | Gauge | Requests per second |
| `apache_total_accesses` | Counter | Total requests |
| `apache_bytes_per_second` | Gauge | Bytes per second |
| `apache_total_kbytes` | Counter | Total KB served |
| `apache_uptime_seconds_total` | Counter | Server uptime |
| `apache_cpu_load` | Gauge | CPU load |
| `apache_connections` | Gauge | Current connections |
| `apache_busy_workers` | Gauge | Busy workers |
| `apache_idle_workers` | Gauge | Idle workers |

---

## Apache mod_status

The metrics come from Apache's mod_status module. Enable it:

```apache
<Location /server-status>
    SetHandler server-status
    Require local
</Location>
```

ExtendedStatus On for more details.

---

## What's Next?

Proceed to **Step 5: MySQL Exporter** to learn about database metrics.

---

## References

- Apache Exporter: https://github.com/Lusitaniae/apache_exporter
- Apache mod_status: https://httpd.apache.org/docs/2.4/mod/mod_status.html
