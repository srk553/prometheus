# Step 6: cAdvisor

## Overview

cAdvisor (Container Advisor) exposes container metrics from Docker. It provides CPU, memory, network, and filesystem statistics for each container running on the system.

## Learning Objectives

- Query container CPU metrics
- Query container memory metrics
- Query container network metrics
- Query container filesystem metrics

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Wait 30 seconds, then access:

- **Prometheus**: http://localhost:9090
- **cAdvisor**: http://localhost:8081

---

## cAdvisor Metrics Overview

cAdvisor provides per-container metrics:

- CPU usage and limits
- Memory usage and limits
- Network receive/transmit
- Filesystem usage
- Container metadata

---

## CPU Metrics

### container_cpu_usage_seconds_total

Total CPU time used (counter).

```promql
# CPU usage by container
container_cpu_usage_seconds_total

# CPU usage rate
rate(container_cpu_usage_seconds_total[5m])
```

---

### container_cpu_cfs_periods_total

CPU CFS (Completely Fair Scheduler) periods.

```promql
# CFS periods
container_cpu_cfs_periods_total
```

---

### container_cpu_throttled_periods_total

Throttled periods (when CPU limit is hit).

```promql
# Throttled periods
container_cpu_throttled_periods_total
```

---

### CPU Throttling Percentage

```promql
# Throttling %
container_cpu_throttled_periods_total / container_cpu_cfs_periods_total * 100
```

---

### container_spec_cpu_quota and container_spec_cpu_period

CPU quota and period.

```promql
# CPU quota
container_spec_cpu_quota

# CPU period
container_spec_cpu_period
```

---

## Memory Metrics

### container_memory_usage_bytes

Current memory usage.

```promql
# Memory usage
container_memory_usage_bytes
```

---

### container_memory_working_set_bytes

Working set memory.

```promql
# Working set
container_memory_working_set_bytes
```

---

### container_memory_rss

RSS (Resident Set Size) memory.

```promql
# RSS memory
container_memory_rss
```

---

### container_memory_cache

Cache memory.

```promql
# Cache memory
container_memory_cache
```

---

### Memory Usage Percentage

```promql
# If limit exists
container_memory_usage_bytes / container_spec_memory_limit_bytes * 100
```

---

### container_spec_memory_limit_bytes

Memory limit.

```promql
# Memory limit
container_spec_memory_limit_bytes
```

---

## Network Metrics

### container_network_receive_bytes_total

Bytes received.

```promql
# Receive bytes
container_network_receive_bytes_total

# Receive rate
rate(container_network_receive_bytes_total[5m])
```

---

### container_network_transmit_bytes_total

Bytes transmitted.

```promql
# Transmit bytes
container_network_transmit_bytes_total

# Transmit rate
rate(container_network_transmit_bytes_total[5m])
```

---

### container_network_receive_packets_total

Packets received.

```promql
# Receive packets
container_network_receive_packets_total
```

---

### container_network_transmit_packets_total

Packets transmitted.

```promql
# Transmit packets
container_network_transmit_packets_total
```

---

### container_network_receive_errors_total

Receive errors.

```promql
# Receive errors
container_network_receive_errors_total
```

---

### container_network_transmit_errors_total

Transmit errors.

```promql
# Transmit errors
container_network_transmit_errors_total
```

---

## Filesystem Metrics

### container_fs_usage_bytes

Filesystem usage.

```promql
# Filesystem usage
container_fs_usage_bytes
```

---

### container_fs_limit_bytes

Filesystem limit.

```promql
# Filesystem limit
container_fs_limit_bytes
```

---

### Filesystem Usage Percentage

```promql
# Usage %
container_fs_usage_bytes / container_fs_limit_bytes * 100
```

---

### container_fs_reads_bytes_total

Bytes read.

```promql
# Read bytes
container_fs_reads_bytes_total
```

---

### container_fs_writes_bytes_total

Bytes written.

```promql
# Write bytes
container_fs_writes_bytes_total
```

---

## Container Info

### container_spec_memory_limit_bytes

Memory limit (0 if unlimited).

```promql
container_spec_memory_limit_bytes
```

---

### container_spec_cpu_quota

CPU quota.

```promql
container_spec_cpu_quota
```

---

### container_start_time_seconds

Container start time.

```promql
container_start_time_seconds
```

---

## Common Queries

### All Container CPU

```promql
# Total CPU rate
sum(rate(container_cpu_usage_seconds_total[5m]))
```

---

### Container CPU by Name

```promql
# CPU rate for specific container
rate(container_cpu_usage_seconds_total{id="/docker/container-name"}[5m])
```

---

### Total Memory Usage

```promql
# Total memory
sum(container_memory_usage_bytes)
```

---

### Network I/O Rate

```promql
# Total receive rate
sum(rate(container_network_receive_bytes_total[5m]))

# Total transmit rate
sum(rate(container_network_transmit_bytes_total[5m]))
```

---

### Containers Running

```promql
# Count containers
count(container_start_time_seconds)
```

---

## Filtering by Container

Filter metrics by container name or ID:

```promql
# Filter by container name
container_cpu_usage_seconds_total{name="prometheus"}

# Filter by container ID prefix
container_memory_usage_bytes{id=~"/docker/.*"}
```

---

## Practice Exercises

### Exercise 1: CPU Usage

Query CPU usage rate:

```promql
rate(container_cpu_usage_seconds_total[5m])
```

### Exercise 2: Memory Usage

Query memory usage:

```promql
container_memory_usage_bytes
```

### Exercise 3: Network

Query network receive rate:

```promql
rate(container_network_receive_bytes_total[5m])
```

### Exercise 4: Filesystem

Query filesystem usage:

```promql
container_fs_usage_bytes
```

### Exercise 5: Throttling

Query CPU throttling:

```promql
container_cpu_throttled_periods_total / container_cpu_cfs_periods_total * 100
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `container_cpu_usage_seconds_total` | Counter | CPU time used |
| `container_memory_usage_bytes` | Gauge | Memory used |
| `container_memory_working_set_bytes` | Gauge | Working set |
| `container_memory_rss` | Gauge | RSS memory |
| `container_memory_cache` | Gauge | Cache memory |
| `container_network_receive_bytes_total` | Counter | Received bytes |
| `container_network_transmit_bytes_total` | Counter | Transmitted bytes |
| `container_fs_usage_bytes` | Gauge | Filesystem used |
| `container_fs_limit_bytes` | Gauge | Filesystem limit |
| `container_spec_memory_limit_bytes` | Gauge | Memory limit |
| `container_start_time_seconds` | Gauge | Start time |

---

## What's Next?

Proceed to **Step 7: SNMP Exporter** to learn about network device monitoring.

---

## References

- cAdvisor: https://github.com/google/cadvisor
- cAdvisor Metrics: https://github.com/google/cadvisor/blob/master/docs/storage/prometheus.md
