# Step 2: Basic Queries

## Overview

PromQL (Prometheus Query Language) is used to query metrics. This step covers the fundamentals: instant queries, filtering, and basic operators.

## Learning Objectives

- Write instant queries in PromQL
- Filter results using label selectors
- Use regular expression matching
- Apply boolean operators

## Starting Prometheus

If Prometheus is not running:

```bash
cd day2
docker compose up -d
```

Wait 10-15 seconds for Prometheus to scrape itself, then access:

```
http://localhost:9090
```

---

## Instant Queries

An instant query evaluates the expression at a single point in time.

### The `up` Metric

The most basic query - checks if targets are up:

```promql
up
```

This returns:
- `1` = target is healthy
- `0` = target is down

### Querying Specific Metrics

```promql
# Total HTTP requests to Prometheus
prometheus_http_requests_total

# Number of time series in memory
prometheus_tsdb_head_series

# Current memory usage
process_resident_memory_bytes

# Build information
prometheus_build_info
```

---

## Label Filtering

Prometheus metrics have labels (key-value pairs). Use filters to narrow results.

### Exact Label Matching

```promql
# Get HTTP requests with GET method
prometheus_http_requests_total{method="GET"}

# Get HTTP requests with POST method
prometheus_http_requests_total{method="POST"}

# Get requests to specific handler
prometheus_http_requests_total{handler="/api/v1/query"}
```

### Multiple Label Filters

```promql
# AND - must match all conditions
prometheus_http_requests_total{method="GET", status="200"}

# OR - match any condition (using | in regex)
prometheus_http_requests_total{code=~"200|302"}
```

### Negative Matching

```promql
# Not equal
prometheus_http_requests_total{method!="OPTIONS"}

# Not matching 
prometheus_http_requests_total{handler!="/metrics"}
# Not with regex for the handler starting with /-/
prometheus_http_requests_total{handler!~"/-/.*"}
```

---

## Regular Expression Matching

Use `=~` for regex matching:

```promql
# Status codes starting with 2
prometheus_http_requests_total{code=~"2.."}

# Status codes 2xx
prometheus_http_requests_total{code=~"^2.."} #need to check

# All except OPTIONS method
prometheus_http_requests_total{code!~"2.."}
```

Regex operators:
- `=~` = regex match
- `!~` = regex not match

---

## Boolean Operators

### Comparison Operators

```promql
# Memory usage in bytes
process_resident_memory_bytes

# Memory in MB (divide by 1024*1024)
process_resident_memory_bytes / 1024 / 1024

# Number of time series
prometheus_tsdb_head_series
```

### Arithmetic Operators

```promql
# Divide by 1 million for readable numbers if the number of time series is large
prometheus_tsdb_head_series / 1000000
```

### Using Comparisons in Filters

```promql
# Time series with more than 1000 series
prometheus_tsdb_head_series > 1000

# Time series with exactly 1 (the prometheus target)
up == 1
```

---

## The `__name__` Label

Every metric has a `__name__` label:

```promql
# Query using label filter
{__name__="up"}

# Short for up{}
{__name__=~"up|process_.*"}
```

---

## Practice Exercises

### Exercise 1: Basic Query

Query the number of HTTP requests by method:

```promql
prometheus_http_requests_total
```

Result shows multiple time series with different labels (method, handler, status).

### Exercise 2: Filter by Label

Get only GET requests:

```promql
prometheus_http_requests_total{handler="/metrics"}
```

### Exercise 3: Multiple Filters

Get GET requests that returned 200:

```promql
prometheus_http_requests_total{handler="/metrics", code="200"}

```

### Exercise 4: Regex Match

Get all successful responses (2xx):

```promql
prometheus_http_requests_total{status=~"2.."}
```

### Exercise 5: Comparison

Find targets that are down:

```promql
up == 0
```

---

## Common Metrics to Practice With

| Metric | Type | Description |
|--------|------|-------------|
| `up` | Gauge | Target status |
| `prometheus_http_requests_total` | Counter | HTTP requests by method, status, handler |
| `prometheus_tsdb_head_series` | Gauge | Time series count |
| `process_resident_memory_bytes` | Gauge | Memory usage |

---

## Query Execution in Prometheus UI

1. Navigate to http://localhost:9090
2. Click "Graph" tab
3. Enter query in expression input
4. Press Enter or click "Execute"
5. View results in:
   - **Table** tab - Shows all matching time series
   - **Graph** tab - Shows time series plot

---

## Viewing Labels

To see all labels for a metric:

```promql
prometheus_http_requests_total
```

Then look at the "Labels" column in the results table.

---

## What's Next?

Proceed to **Step 3: Time Range Functions** to learn how to aggregate data over time ranges.

---

## References

- PromQL Basics: https://prometheus.io/docs/prometheus/latest/querying/basics/
- Operators: https://prometheus.io/docs/prometheus/latest/querying/operators/
