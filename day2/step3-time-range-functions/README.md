# Step 3: Time Range Functions

## Overview

Time range functions aggregate data over a specified time range. They're essential for analyzing metric behavior over periods rather than at a single point.

## Learning Objectives

- Understand time range syntax `[duration]`
- Use aggregation functions over time
- Apply time range functions to real metrics

## Time Range Syntax

The syntax is: `function(metric[duration])`

Examples:
- `[5m]` - Last 5 minutes
- `[10m]` - Last 10 minutes
- `[1h]` - Last 1 hour
- `[5m30s]` - 5 minutes 30 seconds

---

## Starting Prometheus

Make sure Prometheus is running:

```bash
cd day2
docker compose up -d
```

Wait 15-30 seconds for data to accumulate, then test queries at:

```
http://localhost:9090
```

---

## Common Time Range Functions

### 1. sum_over_time()

Sum of all values in the time range.

```promql
# Total HTTP requests in the last 5 minutes
sum_over_time(prometheus_http_requests_total[5m])
```

Useful when: You want the total count over a period.

---

### 2. avg_over_time()

Average value over the time range.

```promql
# Average number of http requestz in last 10 minutes
avg_over_time(prometheus_http_requests_total[10m])

# Average memory usage over last 5 minutes
avg_over_time(process_resident_memory_bytes[5m]) / 1024 / 1024
```

Useful when: You want to see the typical value over time.

---

### 3. min_over_time()

Minimum value in the time range.

```promql
# Minimum time series count in last 10 minutes
min_over_time(process_resident_memory_bytes[10m])/1024/1024
```

Useful when: Finding the lowest point during a period.

---

### 4. max_over_time()

Maximum value in the time range.

```promql
# Maximum time series count in last 10 minutes
max_over_time(process_resident_memory_bytes[10m])/1024/1024
```

Useful when: Finding peaks during a period.

---

### 5. count_over_time()

Number of samples in the time range.

```promql
# How many samples were collected in last 5 minutes
# With 15s scrape interval, should be ~20 - 4  per min times 5 minutes
count_over_time(prometheus_http_requests_total[5m])
```

Useful when: Checking if scrapes are happening as expected.

---

### 6. stddev_over_time()

Standard deviation over the time range.

```promql
# Standard deviation of memory usage
stddev_over_time(process_resident_memory_bytes[10m])
```

Useful when: Understanding metric variability.

---

## Time Range with Labels

Time range functions work with filtered metrics:

```promql
# Sum of requests only
sum_over_time(prometheus_http_requests_total[5m])

# Average of successful responses (2xx)
avg_over_time(prometheus_http_requests_total{code=~"2.."}[10m])
```

---

## Combining Functions

### Range with Rate

Often combined with `rate()` (covered in Step 4):

```promql
# This is covered in Step 4, but for context:
rate(prometheus_http_requests_total[5m])
```

---

## Practical Examples

### Example 1: Memory Range

Check how memory has been behaving:

```promql
# Current memory
process_resident_memory_bytes

# Average memory over last 5 minutes
avg_over_time(process_resident_memory_bytes[5m])

# Min and max memory over last 10 minutes
min_over_time(process_resident_memory_bytes[10m])
max_over_time(process_resident_memory_bytes[10m])
```

### Example 2: HTTP Request Range

Analyze request patterns:

```promql
# Total requests in last 5 minutes
sum_over_time(prometheus_http_requests_total[5m])

# Average requests per second over last 5 minutes
sum_over_time(prometheus_http_requests_total[5m]) / 300
```

### Example 3: Time Series Count

Monitor series cardinality:

```promql
# Current series count
prometheus_tsdb_head_series

# Average series count over last hour
avg_over_time(prometheus_tsdb_head_series[1h])

# Peak series count over last hour
max_over_time(prometheus_tsdb_head_series[1h])
```

---

## Time Durations Reference

| Notation | Meaning |
|----------|---------|
| `s` | Seconds |
| `m` | Minutes |
| `h` | Hours |
| `d` | Days |
| `w` | Weeks |

Examples:
- `30s` - 30 seconds
- `5m` - 5 minutes
- `1h` - 1 hour
- `12h` - 12 hours
- `7d` - 7 days

---

## Common Mistakes

### 1. Forgetting the Range

```promql
# Wrong - instant query, no time range
avg_over_time(prometheus_tsdb_head_series)

# Correct - with time range
avg_over_time(prometheus_tsdb_head_series[5m])
```

### 2. Too Short Range

```promql
# With 15s scrape interval, 5 seconds might miss data
avg_over_time(prometheus_tsdb_head_series[5s])  # May have 0 samples

# Better - at least 1 minute to ensure samples
avg_over_time(prometheus_tsdb_head_series[1m])
```

---

## Practice Exercises

### Exercise 1: Basic Range

Query the average time series count over the last 5 minutes:

```promql
avg_over_time(prometheus_tsdb_head_series[5m])
```

### Exercise 2: Filtered Range

Query average  requests over last 5 minutes:

```promql
avg_over_time(prometheus_http_requests_total[5m])
```

### Exercise 3: Min/Max Range

Find the min and max memory usage:

```promql
min_over_time(process_resident_memory_bytes[10m])
max_over_time(process_resident_memory_bytes[10m])
```

### Exercise 4: Count Range

Check how many samples were collected:

```promql
count_over_time(prometheus_http_requests_total[10m])
```

---

## What's Next?

Proceed to **Step 4: Rate & Derivative Functions** to learn how to calculate rates of change.

---

## References

- PromQL Functions: https://prometheus.io/docs/prometheus/latest/querying/functions/
