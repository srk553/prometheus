# Step 4: Rate & Derivative Functions

## Overview

Rate and derivative functions calculate how metrics change over time. This is essential for understanding trends, detecting anomalies, and converting cumulative counters into meaningful rates.

## Learning Objectives

- Calculate per-second rates from counters
- Calculate derivatives from gauges
- Understand when to use each function

## Starting Prometheus

Make sure Prometheus is running:

```bash
cd day2
docker compose up -d
```

Generate some traffic by accessing the Prometheus UI or making requests:

```bash
# Make a few requests to generate metrics
curl http://localhost:9090/-/healthy
curl http://localhost:9090/api/v1/query
curl http://localhost:9090/graph
```

Then query at http://localhost:9090

---

## Rate Functions (For Counters)

Counters only increase, so we use `rate()` to calculate per-second increase.

### rate()

Calculates the per-second rate of increase.

```promql
# HTTP requests per second (last 5 minutes)
rate(prometheus_http_requests_total[5m])

# CPU usage rate (if available)
rate(process_cpu_seconds_total[5m])
```

**Important**: Always use with a time range (e.g., `[5m]`)

### increase()

Returns the total increase over the time range.

```promql
# Total HTTP requests in last 1 minutes
increase(prometheus_http_requests_total{handler="/metrics"}[1m])

# Total HTTP requests in last 1 hour
increase(prometheus_http_requests_total{handler="/metrics"}[1h])```

**Use case**: When you want the actual count, not the rate.

### irate()

Instant rate - calculates rate based on the last two data points.

```promql
# Instant rate (better for volatile metrics)
irate(prometheus_http_requests_total[5m])
```

**When to use**: For metrics that change rapidly and you want the latest rate.

**Caution**: Can be spikey; better for dashboards than alerts.

---

## Derivative Functions (For Gauges)

Gauges can go up and down, so we use `deriv()` to calculate the rate of change.

### deriv()

Calculates the per-second derivative (rate of change).

```promql
# Rate of change of memory usage per second
deriv(process_resident_memory_bytes[5m])
```

### iderv()

Instant derivative - based on last two points. not available dont use

```promql
# Instant derivative
  ideriv(prometheus_http_seconds_total[5m])
```
no such funciton

### delta()

Returns the difference between first and last value in range.

```promql
# Total change in memory over 5 minutes
delta(process_resident_memory_bytes[5m])
```

---

## When to Use Which?

| Function | Use With | Returns |
|----------|----------|---------|
| `rate()` | Counters | Per-second rate |
| `irate()` | Counters (volatile) | Instant per-second rate |
| `increase()` | Counters | Total increase in period |
| `deriv()` | Gauges | Per-second rate of change |
| `delta()` | Gauges | Total change in period |

---

## Practical Examples

### Example 1: HTTP Request Rate

```promql
# Requests per second over last 5 minutes
rate(prometheus_http_requests_total[5m])

# Requests per second by method
rate(prometheus_http_requests_total{method="GET"}[5m])
```

### Example 2: Requests Over Time Period

```promql
# Total GET requests in last hour
increase(prometheus_http_requests_total{method="GET"}[1h])

# Total requests in last 5 minutes
increase(prometheus_http_requests_total[5m])
```

### Example 3: Memory Growth Rate

```promql
# Memory growth per second (if growing)
deriv(process_resident_memory_bytes[10m])

# Total memory change over 10 minutes
delta(process_resident_memory_bytes[10m])
```

---

## Rate with Aggregations

Combine `rate()` with aggregations:

```promql
# Total requests per second across all endpoints
sum(rate(prometheus_http_requests_total[5m]))

# Requests per second by method
sum by (method) (rate(prometheus_http_requests_total[5m]))
```

---

## Common Mistakes

### 1. Forgetting the Time Range

```promql
# Wrong - rate requires a time range
rate(prometheus_http_requests_total)

# Correct
rate(prometheus_http_requests_total[5m])
```

### 2. Using rate() on Gauges

```promql
# Wrong - use deriv() for gauges
rate(process_resident_memory_bytes[5m])  # Don't do this

# Correct - use deriv()
deriv(process_resident_memory_bytes[5m])
```

### 3. Using rate() with Too Short Range

```promql
# Too short - might not have enough data points
rate(prometheus_http_requests_total[15s])

# Better - allows for more accurate calculation
rate(prometheus_http_requests_total[1m])
```

**Recommendation**: Use at least 4x the scrape interval (e.g., 1m for 15s scrape)

---

## Generating Test Data

To see rate functions in action, generate some HTTP traffic:

```bash
# Generate some requests
for i in {1..20}; do
  curl -s http://localhost:9090/graph > /dev/null
  sleep 1
done
```

Then query:

```promql
rate(prometheus_http_requests_total{handler="/graph"}[1m])
```

---

## Practice Exercises

### Exercise 1: Basic Rate

Calculate HTTP requests per second:

```promql
rate(prometheus_http_requests_total[5m])
```

### Exercise 2: Increase

Get total increase in requests:

```promql
increase(prometheus_http_requests_total[5m])
```

### Exercise 3: Rate by Method

Requests per second by HTTP method:

```promql
rate(prometheus_http_requests_total{handler="/graph"}[5m])
```

Then filter:

```promql
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9090/graph
```

### Exercise 4: Derivative

Calculate memory derivative:

```promql
deriv(process_resident_memory_bytes[10m])
```

### Exercise 5: Sum Rate

Total requests per second:

```promql
sum(rate(prometheus_http_requests_total[5m]))
```

---

## Summary

| Function | Best For |
|----------|----------|
| `rate()` | Most counter-based rates |
| `irate()` | Volatile counters |
| `increase()` | Total count over period |
| `deriv()` | Gauge rate of change |
| `delta()` | Gauge total change |

---

## What's Next?

Proceed to **Step 5: Aggregations** to learn how to aggregate across multiple time series.

---

## References

- PromQL Functions: https://prometheus.io/docs/prometheus/latest/querying/functions/
