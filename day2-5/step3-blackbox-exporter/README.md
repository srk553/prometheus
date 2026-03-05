# Step 3: Blackbox Exporter

## Overview

Blackbox Exporter allows probing of HTTP, HTTPS, TCP, DNS, and ICMP endpoints. It's used to monitor endpoint availability, response times, and SSL certificate validity from Prometheus's perspective.

## Learning Objectives

- Query HTTP probe metrics
- Calculate uptime
- Monitor response times
- Check SSL certificate expiry

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Access:

- **Prometheus**: http://localhost:9090
- **Blackbox Exporter**: http://localhost:9115

---

## Blackbox Metrics Overview

The blackbox-exporter probes targets and exposes results:

- `probe_success` - Whether probe succeeded
- `probe_duration_seconds` - Time taken
- `probe_http_status_code` - HTTP status code
- `probe_ssl_earliest_cert_expiry` - SSL certificate expiry

---

## Uptime Metrics

### probe_success

Whether the probe succeeded (1 = success, 0 = failure).

```promql
# All probe results
probe_success

# Filter by target
probe_success{target="http://nginx"}
```

---

### Uptime Percentage

```promql
# Uptime as percentage
probe_success * 100

# Average uptime
avg(probe_success) * 100
```

---

## Response Time Metrics

### probe_duration_seconds

Time taken for the probe in seconds.

```promql
# All probe durations
probe_duration_seconds

# Average response time
avg(probe_duration_seconds)

# Max response time
max(probe_duration_seconds)
```

---

### Response Time by Target

```promql
# Response time for specific target
probe_duration_seconds{target="http://nginx"}

# Response time for all HTTP targets
probe_duration_seconds{job="blackbox-http"}
```

---

## HTTP-Specific Metrics

### probe_http_status_code

HTTP status code returned.

```promql
# Status codes
probe_http_status_code

# Count by status
count by (probe_http_status_code) (probe_http_status_code)
```

---

### probe_http_content_length

Content length of response.

```promql
# Content length
probe_http_content_length
```

---

### probe_http_redirects

Number of redirects followed.

```promql
# Redirect count
probe_http_redirects
```

---

## SSL Certificate Metrics

### probe_ssl_earliest_cert_expiry

SSL certificate expiry timestamp (Unix time).

```promql
# Certificate expiry (Unix timestamp)
probe_ssl_earriesi_cert_expiry
```

---

### Days Until SSL Expiry

```promql
# Days until expiry
(probe_ssl_earliest_cert_expiry - time()) / 86400
```

---

### SSL Expiry Warning

```promql
# SSL expiring within 30 days
(probe_ssl_earliest_cert_expiry - time()) / 86400 < 30
```

---

## DNS Metrics

### probe_dns_lookup_duration_seconds

DNS lookup time.

```promql
# DNS lookup time
probe_dns_lookup_duration_seconds
```

---

## TCP Metrics

### probe_tcp_connect_duration_seconds

TCP connection time.

```promql
# TCP connect time
probe_tcp_connect_duration_seconds
```

---

## Common Queries

### Overall Uptime

```promql
# Uptime percentage
avg(probe_success) * 100
```

---

### Average Response Time

```promql
# Average response time in seconds
avg(probe_duration_seconds)
```

---

### Slowest Endpoints

```promql
# Top 5 slowest
topk(5, probe_duration_seconds)
```

---

### Failed Probes

```promql
# Currently failing
probe_success == 0
```

---

### SSL Expiring Soon

```promql
# SSL certs expiring in 30 days
(probe_ssl_earliest_cert_expiry - time()) / 86400 < 30
```

---

## Generating Test Probes

The Prometheus config includes blackbox HTTP probing to nginx, apache, and itself.

Query the results:

```promql
# All HTTP probes
probe_success{job="blackbox times
probe_duration-http"}

# Response_seconds{job="blackbox-http"}
```

---

## Practice Exercises

### Exercise 1: Uptime

Query uptime percentage:

```promql
avg(probe_success) * 100
```

### Exercise 2: Response Time

Query average response time:

```promql
avg(probe_duration_seconds)
```

### Exercise 3: Status Codes

Query HTTP status codes:

```promql
probe_http_status_code
```

### Exercise 4: SSL

Query SSL expiry in days:

```promql
(probe_ssl_earliest_cert_expiry - time()) / 86400
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `probe_success` | Gauge | Probe success (1/0) |
| `probe_duration_seconds` | Gauge | Probe duration |
| `probe_http_status_code` | Gauge | HTTP status code |
| `probe_http_content_length` | Gauge | Response size |
| `probe_http_redirects` | Gauge | Redirect count |
| `probe_ssl_earliest_cert_expiry` | Gauge | SSL expiry timestamp |
| `probe_dns_lookup_duration_seconds` | Gauge | DNS lookup time |
| `probe_tcp_connect_duration_seconds` | Gauge | TCP connect time |

---

## What's Next?

Proceed to **Step 4: Apache Exporter** to learn about Apache metrics.

---

## References

- Blackbox Exporter: https://github.com/prometheus/blackbox_exporter
- Blackbox Configuration: https://github.com/prometheus/blackbox_exporter#configuration
