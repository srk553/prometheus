# Step 1: Node Exporter

## Overview

Node Exporter exposes hardware and OS metrics for Linux systems. It's one of the most commonly used exporters, providing CPU, memory, disk, and network statistics.

## Learning Objectives

- Query CPU metrics
- Query memory metrics
- Query disk metrics
- Query network metrics

## Starting Services

```bash
cd day2-5
docker compose up -d
```

Wait 30 seconds for all services to start, then access:

- **Prometheus**: http://localhost:9090
- **Node Exporter**: http://localhost:9100

---

## CPU Metrics

### node_cpu_seconds_total

Counter showing CPU time spent in each mode.

```promql
# CPU time by mode
node_cpu_seconds_total

# Filter by mode (user, system, idle, iowait, etc.)
node_cpu_seconds_total{mode="user"}
node_cpu_seconds_total{mode="system"}
node_cpu_seconds_total{mode="idle"}
```

### Calculate CPU Usage Percentage

```promql
# CPU usage rate (not idle)
rate(node_cpu_seconds_total{mode!="idle"}[5m])

# CPU usage percentage
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

---

## Memory Metrics

### node_memory_MemTotal_bytes

Total system memory.

```promql
# Total memory
node_memory_MemTotal_bytes

# Available memory
node_memory_MemAvailable_bytes

# Used memory
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes
```

### Memory Usage Percentage

```promql
# Memory usage percentage
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100
```

### Other Memory Metrics

```promql
# Memory buffers
node_memory_MemBuffers_bytes

# Memory cache
node_memory_MemCached_bytes

# Swap total
node_memory_SwapTotal_bytes

# Swap free
node_memory_SwapFree_bytes
```

---

## Disk Metrics

### node_filesystem_size_bytes

Filesystem size.

```promql
# All filesystems
node_filesystem_size_bytes

# Available space
node_filesystem_avail_bytes

# Used space
node_filesystem_size_bytes - node_filesystem_avail_bytes
```

### Disk Usage Percentage

```promql
# By mount point
(node_filesystem_size_bytes{mountpoint="/"} - node_filesystem_avail_bytes{mountpoint="/"}) / node_filesystem_size_bytes{mountpoint="/"} * 100
```

---

## Network Metrics

### node_network_receive_bytes_total

Bytes received per network interface.

```promql
# Receive bytes by interface
node_network_receive_bytes_total{device!="lo"}

# Receive rate
rate(node_network_receive_bytes_total{device!="lo"}[5m])
```

### node_network_transmit_bytes_total

Bytes transmitted per network interface.

```promql
# Transmit bytes by interface
node_network_transmit_bytes_total{device!="lo"}

# Transmit rate
rate(node_network_transmit_bytes_total{device!="lo"}[5m])
```

---

## Disk I/O Metrics

### node_disk_io_time_seconds_total

Time spent on disk I/O.

```promql
# I/O time
node_disk_io_time_seconds_total

# I/O rate
rate(node_disk_io_time_seconds_total[5m])
```

### node_disk_read_bytes_total / node_disk_written_bytes_total

```promql
# Read bytes
node_disk_read_bytes_total

# Write bytes
node_disk_written_bytes_total

# Read/Write rate
rate(node_disk_read_bytes_total[5m])
rate(node_disk_written_bytes_total[5m])
```

---

## Load Average

### node_load1, node_load5, node_load15

System load averages.

```promql
# Load average (1, 5, 15 minutes)
node_load1
node_load5
node_load15
```

---

## System Uptime

### node_time_seconds - node_boot_time_seconds

System uptime calculation.

```promql
# System uptime in seconds
node_time_seconds - node_boot_time_seconds

# Uptime in days
(node_time_seconds - node_boot_time_seconds) / 86400
```

---

## Common Queries

### System Overview

```promql
# CPU usage %
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Memory usage %
_memory_MemTotal(node_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100

# Disk usage %
(node_filesystem_size_bytes{mountpoint="/"} - node_filesystem_avail_bytes{mountpoint="/"}) / node_filesystem_size_bytes{mountpoint="/"} * 100
```

### Network Traffic

```promql
# Total receive rate
sum(rate(node_network_receive_bytes_total{device!="lo"}[5m]))

# Total transmit rate
sum(rate(node_network_transmit_bytes_total{device!="lo"}[5m]))
```

---

## Practice Exercises

### Exercise 1: CPU Usage

Query current CPU usage:

```promql
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
```

### Exercise 2: Memory

Query memory usage:

```promql
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes * 100
```

### Exercise 3: Disk

Query disk space:

```promql
node_filesystem_avail_bytes{mountpoint="/"}
```

### Exercise 4: Network

Query network receive rate:

```promql
rate(node_network_receive_bytes_total{device="eth0"}[5m])
```

---

## Useful Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `node_cpu_seconds_total` | Counter | CPU time by mode |
| `node_memory_MemTotal_bytes` | Gauge | Total memory |
| `node_memory_MemAvailable_bytes` | Gauge | Available memory |
| `node_filesystem_size_bytes` | Gauge | Filesystem size |
| `node_filesystem_avail_bytes` | Gauge | Available space |
| `node_network_receive_bytes_total` | Counter | Received bytes |
| `node_network_transmit_bytes_total` | Counter | Transmitted bytes |
| `node_load1` | Gauge | Load average 1min |
| `node_disk_io_time_seconds_total` | Counter | Disk I/O time |

---

## What's Next?

Proceed to **Step 2: Nginx Exporter** to learn about web server metrics.

---

## References

- Node Exporter: https://github.com/prometheus/node_exporter
- Node Exporter Full List: https://prometheus.io/docs/instrumenting/exporters/#node-exporter
