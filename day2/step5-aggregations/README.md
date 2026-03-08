# Step 5: Aggregations

## Overview

Aggregation operators combine multiple time series into single values. They're essential for understanding overall system behavior across many targets or metrics.

## Learning Objectives

- Use basic aggregation operators
- Apply aggregations with filtering
- Understand aggregation behavior

## Starting Prometheus

Make sure Prometheus is running:

```bash
cd day2
docker compose up -d
```

---

## Aggregation Operators

### 1. sum()

Sum of all values.

```promql
# Total HTTP requests across all endpoints
sum(prometheus_http_requests_total)

# Total requests in last 5 minutes
sum(increase(prometheus_http_requests_total[5m]))
```

### 2. avg()

Average of all values.

```promql
# Average http requests 
avg(prometheus_http_requests_total)
```

### 3. min() / max()

Minimum or maximum value.

```promql
# Minimum http requests 
min(prometheus_http_requests_total)

# Maximum http requests 
max(prometheus_http_requests_total)
```

### 4. count()

Count of time series.

```promql
# How many time series for HTTP requests
count(prometheus_http_requests_total)

# How many /metrics endpoints
count(prometheus_http_requests_total{handler="/metrics"})
```

### 5. topk() / bottomk()

Top or bottom k values.

```promql
# Top 5 largest http_requests
topk(5, prometheus_http_requests_total)

# Bottom 3 smallest values
bottomk(3, prometheus_http_requests_total)
```

### 6. stddev() / stdvar()

Standard deviation and variance.

```promql
# Standard deviation of time series
stddev(prometheus_http_requests_total)

# Variance of time series
stdvar(prometheus_http_requests_total)
```

---

## Aggregation Without Grouping

### sum() - Total Requests

```promql
# Sum all HTTP requests
sum(prometheus_http_requests_total)
```

This sums ALL time series that match.

### count() - Number of Series

```promql
# How many different time series?
count(prometheus_http_requests_total)
```

---

## Common Examples

### Example 1: Total HTTP Requests

```promql
# All HTTP requests
sum(prometheus_http_requests_total)

# Over last 5 minutes
sum(increase(prometheus_http_requests_total[5m]))
```

### Example 2: Requests by Method

```promql
# Total by method (using group_left - see Step 6)
sum by (method) (prometheus_http_requests_total)
```

For now, let's use a simpler approach with filters:

```promql
# handlers requests total
sum(prometheus_http_requests_total{handler="/metrics"})

# succesufl requests total  
sum(prometheus_http_requests_total{code="200"})
```

### Example 3: Average Memory

```promql
# Average memory usage
avg(process_resident_memory_bytes)

# In MB
avg(process_resident_memory_bytes) / 1024 / 1024
```

### Example 4: Top Time Series

```promql
# Top 3 endpoints by request count
topk(3, sum by (handler) (prometheus_http_requests_total))
```

---

## Combining with Rate Functions

Aggregations work well with rate functions:

```promql
# Requests per second total
sum(rate(prometheus_http_requests_total[5m]))

# Per-method rate
sum by (method) (rate(prometheus_http_requests_total[5m]))
```

---

## Practice Exercises

### Exercise 1: Sum All

Sum all HTTP requests:

```promql
sum(prometheus_http_requests_total)
```

### Exercise 2: Average

Average time series count:

```promql
avg(prometheus_tsdb_head_series)
```

### Exercise 3: Count

Count how many time series:

```promql
count(prometheus_http_requests_total)
```

### Exercise 4: Top

Top 3 values:

```promql
topk(3, prometheus_tsdb_head_series)
```

### Exercise 5: Min/Max

Find min and max:

```promql
min(prometheus_tsdb_head_series)
max(prometheus_tsdb_head_series)
```

### Exercise 6: Combined with Rate

Requests per second:

```promql
sum(rate(prometheus_http_requests_total[5m]))
```

---

## Aggregation Reference

| Operator | Description | Example |
|----------|-------------|---------|
| `sum()` | Sum all values | `sum(requests)` |
| `avg()` | Average values | `avg(requests)` |
| `min()` | Minimum value | `min(requests)` |
| `max()` | Maximum value | `max(requests)` |
| `count()` | Count of series | `count(requests)` |
| `topk()` | Top k values | `topk(5, requests)` |
| `bottomk()` | Bottom k values | `bottomk(3, requests)` |
| `stddev()` | Standard deviation | `stddev(requests)` |
| `stdvar()` | Variance | `stdvar(requests)` |

---

## What's Next?

Proceed to **Step 6: Group By Queries** to learn how to group by specific labels.

---

## References

- PromQL Aggregation: https://prometheus.io/docs/prometheus/latest/querying/aggregations/
