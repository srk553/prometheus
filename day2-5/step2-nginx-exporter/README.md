# Step 2: Nginx Exporter

## Overview

Nginx Exporter exposes metrics from Nginx's stub status module. It provides connection states, request counts, and other Nginx-specific statistics.

## Learning Objectives

- Query connection states
- Query request metrics
- Understand Nginx-specific metrics

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Wait 30 seconds, then access:

- **Prometheus**: http://localhost:9090
- **Nginx**: http://localhost:80
- **Nginx Exporter**: http://localhost:9113/metrics

---

## Nginx Metrics Overview

The nginx-exporter scrapes Nginx's `/stub_status` endpoint which provides:

- Active connections
- Connection states (reading, writing, waiting)
- Total requests
- SSL statistics (if HTTPS)

---

## Connection Metrics

### nginx_connections_active

Current active connections.

```promql
# Active connections
nginx_connections_active
```

---

### nginx_connections_reading

Connections in reading state.

```promql
# Reading connections
nginx_connections_reading
```

---

### nginx_connections_writing

Connections in writing state.

```promql
# Writing connections
nginx_connections_writing
```

---

### nginx_connections_waiting

Idle connections waiting for requests.

```promql
# Waiting (idle) connections
nginx_connections_waiting
```

---

### nginx_connections_accepted

Total accepted connections (counter).

```promql
# Accepted connections
nginx_connections_accepted
```

---

### nginx_connections_handled

Total handled connections (counter).

```promql
# Handled connections
nginx_connections_handled
```

---

## Request Metrics

### nginx_http_requests_total

Total HTTP requests (counter).

```promql
# Total requests
nginx_http_requests_total
```

---

### Request Rate

```promql
# Requests per second
rate(nginx_http_requests_total[5m])
```

---

## Connection States Breakdown

### All Connection States

```promql
nginx_connections_active
nginx_connections_reading
nginx_connections_writing
nginx_connections_waiting
```

---

### Connection States Sum

```promql
# Sum of all states should equal active
nginx_connections_reading + nginx_connections_writing + nginx_connections_waiting
```

---

## Common Queries

### Total Active Connections

```promql
nginx_connections_active
```

### Requests Per Second

```promql
rate(nginx_http_requests_total[5m])
```

### Total Requests in Last Hour

```promql
increase(nginx_http_requests_total[1h])
```

### Connection Utilization

```promql
# If you know max connections (e.g., worker_connections)
nginx_connections_active / 1024 * 100  # Assuming 1024 max
```

---

## Generating Traffic

Generate some requests to see metrics change:

```bash
# Make requests to Nginx
for i in {1..50}; do
  curl -s http://localhost/ > /dev/null
  curl -s http://localhost/status > /dev/null
  sleep 1
done
```

Then query:

```promql
rate(nginx_http_requests_total[1m])
```

---

## Practice Exercises

### Exercise 1: Active Connections

Query active connections:

```promql
nginx_connections_active
```

### Exercise 2: Requests Rate

Query requests per second:

```promql
rate(nginx_http_requests_total[5m])
```

### Exercise 3: Connection States

Query all connection states:

```promql
nginx_connections_reading
nginx_connections_writing
nginx_connections_waiting
```

### Exercise 4: Total Requests

Query total requests:

```promql
increase(nginx_http_requests_total[10m])
```

---

## Nginx Stub Status

The metrics come from Nginx's stub_status module. Enable it in your Nginx config:

```nginx
server {
    location /status {
        stub_status on;
        allow 127.0.0.1;
        allow ::1;
        deny all;
    }
}
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `nginx_connections_active` | Gauge | Active connections |
| `nginx_connections_reading` | Gauge | Reading request |
| `nginx_connections_writing` | Gauge | Sending response |
| `nginx_connections_waiting` | Gauge | Idle connections |
| `nginx_connections_accepted` | Counter | Accepted connections |
| `nginx_connections_handled` | Counter | Handled connections |
| `nginx_http_requests_total` | Counter | Total HTTP requests |

---

## What's Next?

Proceed to **Step 3: Blackbox Exporter** to learn about endpoint probing.

---

## References

- Nginx Exporter: https://github.com/nginx/nginx-prometheus-exporter
- Nginx Stub Status: https://nginx.org/en/docs/http/ngx_http_stub_status_module.html
