# Step 1: Metric Types

## Overview

Prometheus supports four core metric types. Understanding these is fundamental to writing effective PromQL queries. Each type has different characteristics and use cases.

## Learning Objectives

- Understand the four metric types in Prometheus
- Identify metric types by their behavior
- Know when to use each metric type

## The Four Metric Types

### 1. Counters

**Definition**: A cumulative metric that only increases or resets to zero. Used for things that only go up.

**Characteristics**:
- Starts at 0
- Can only increase (or reset to 0 on restart)
- Use `rate()` or `increase()` to calculate rates

**Examples in Prometheus**:
```promql
# Total HTTP requests received
prometheus_http_requests_total

# Total CPU time used
process_cpu_seconds_total

# Total bytes received
process_network_receive_bytes_total
```

**When to use**: Request counts, error counts, bytes sent/received, operation counts

---

### 2. Gauges

**Definition**: A metric that can go up and down arbitrarily. Represents a snapshot of a current state.

**Characteristics**:
- Can increase or decrease
- No guaranteed monotonic behavior
- Query directly without rate conversion

**Examples in Prometheus**:
```promql
# Current memory usage
process_resident_memory_bytes

# Number of time series in memory
prometheus_tsdb_head_series

# Target availability (1 = up, 0 = down)
up

# Current number of goroutines
go_goroutines
```

**When to use**: Memory usage, CPU load, connection counts, temperatures, queue sizes

---

### 3. Histograms

**Definition**: A distribution metric that samples observations into configurable buckets. Provides count, sum, and bucket information.

**Characteristics**:
- Automatically creates multiple time series with `_bucket` suffix
- Includes `_sum` and `_count` series
- Used with `histogram_quantile()` function

**Note**: Prometheus's built-in metrics don't include histograms by default. This is for reference:

```
prometheus_http_response_size_bytes_bucket{handler="/assets/*filepath", instance="localhost:9090", job="prometheus", le="100.0"}
```

```promql
# Example (not available in default Prometheus)
http_request_duration_seconds_bucket{le="0.1"}
http_request_duration_seconds_bucket{le="0.2"}
http_request_duration_seconds_bucket{le="0.5"}
http_request_duration_seconds_bucket{le="+Inf"}
http_request_duration_seconds_sum
http_request_duration_seconds_count
```

**When to use**: Request latency, response sizes, processing times

---

### 4. Summaries

**Definition**: Similar to histograms but calculates quantiles on the client side. More resource-intensive but more accurate for certain use cases.

**Characteristics**:
- Provides quantile metrics directly
- Cannot aggregate quantiles across instances
- Less commonly used than histograms

**Note**: Summaries are less common in practice. Most use histograms instead.

```
prometheus_engine_query_duration_seconds 
```

is a Prometheus internal metric that measures how long Prometheus takes to execute queries in the query engine.

| slice                 | Meaning                                 |
| --------------------- | --------------------------------------- |
| `inner_eval`          | actual evaluation of PromQL expressions |
| `prepare_time`        | time preparing the query                |
| `result_sort`         | sorting query results                   |
| `query_result_append` | assembling final results                |

Why it is a Summary

Because it exposes:

- quantile labels (0.5, 0.9, 0.99)

- _sum

- _count

Summary → Quantiles

Histogram → Buckets (bins)

---

## Identifying Metric Types

### In Prometheus UI

1. Go to http://localhost:9090
2. Click "Graph" tab
3. Type a metric name like `prometheus_http_requests_total`
4. Look at the TYPE column in the result table

### Using the Type Label

```promql
# Query all metrics of a specific type
prometheus_http_requests_total

# Check the type via metrics endpoint
curl http://localhost:9090/metrics | grep "^prometheus_http_requests_total"
```

---

## Metric Type Detection Exercise

Start Prometheus and try these queries:

### Counters (should only increase)

```promql
prometheus_http_requests_total
process_cpu_seconds_total
```

### Gauges (can go up and down)

```promql
up
prometheus_tsdb_head_series
process_resident_memory_bytes
```

---

## Quick Reference

| Type | Behavior | Query Function | Use Case |
|------|----------|----------------|----------|
| Counter | Only increases | `rate()`, `increase()` | Request counts |
| Gauge | Up/down | Direct query | Current values |
| Histogram | Bucketed | `histogram_quantile()` | Latency distributions |
| Summary | Quantiles | Direct quantile | Latency (client-side) |

---

## Verifying Metric Types in Prometheus

To see all available metrics and their types:

```bash
# View all metrics with types
curl http://localhost:9090/metrics | grep "^prometheus_" | head -30
```

Or in the Prometheus UI:

1. Go to http://localhost:9090
2. Click "Graph"
3. Type any metric name to see suggestions
4. Check the "Type" column

---

## What's Next?

Now that you understand metric types, proceed to **Step 2: Basic Queries** to learn how to query these metrics with PromQL.

## References

- Prometheus Metric Types: https://prometheus.io/docs/concepts/metric_types/
