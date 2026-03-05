# Step 6: Group By Queries

## Overview

Group by allows you to aggregate by specific labels, showing breakdowns by categories like HTTP method, status code, endpoint, etc.

## Learning Objectives

- Use `by` to group by specific labels
- Use `without` to exclude labels
- Combine grouping with aggregations

## Starting Prometheus

Make sure Prometheus is running:

```bash
cd day2
docker compose up -d
```

---

## The `by` Clause

`by (label)` groups the results by the specified labels.

### Syntax

```promql
aggregation by (label1, label2) (metric)
```

### Example: Group by Method

```promql
# Group HTTP requests by method
sum by (method) (prometheus_http_requests_total)
```

Results:
- `{method="GET"}` = value
- `{method="POST"}` = value
- `{method="PUT"}` = value

### Example: Group by Status

```promql
# Group by status code
sum by (status) (prometheus_http_requests_total)
```

### Example: Group by Handler

```promql
# Group by endpoint
sum by (handler) (prometheus_http_requests_total)
```

---

## The `without` Clause

`without (label)` groups by all labels EXCEPT the specified ones.

### Syntax

```promql
aggregation without (label1, label2) (metric)
```

### Example: Without Instance

```promql
# Sum all, but remove instance label from grouping
sum without (instance) (prometheus_http_requests_total)
```

This groups by all labels EXCEPT `instance`.

---

## by vs without

| Clause | Behavior |
|--------|----------|
| `by (method)` | Group ONLY by method |
| `without (method)` | Group by everything EXCEPT method |

### Practical Difference

```promql
# With by - keeps only method in output
sum by (method) (prometheus_http_requests_total)
# Result: {method="GET"} 123, {method="POST"} 456

# With without - keeps all other labels
sum without (method) (prometheus_http_requests_total)
# Result: {handler="/api", instance="localhost:9090", method="GET"} 123
```

---

## Multiple Labels

### Group by Multiple Labels

```promql
# Group by method AND status
sum by (method, status) (prometheus_http_requests_total)
```

Results:
- `{method="GET", status="200"}` = value
- `{method="GET", status="404"}` = value
- `{method="POST", status="201"}` = value

### More Complex Grouping

```promql
# Group by handler and status
sum by (handler, status) (prometheus_http_requests_total)
```

---

## Common Examples

### Example 1: Requests by HTTP Method

```promql
# Total requests by method
sum by (method) (prometheus_http_requests_total)
```

### Example 2: Requests by Status Code

```promql
# Total requests by status
sum by (status) (prometheus_http_requests_total)
```

### Example 3: Requests by Handler

```promql
# Total requests by endpoint
sum by (handler) (prometheus_http_requests_total)
```

### Example 4: Method and Status Combined

```promql
# Breakdown by method and status
sum by (method, status) (prometheus_http_requests_total)
```

### Example 5: Rate by Group

```promql
# Requests per second by method
sum by (method) (rate(prometheus_http_requests_total[5m]))
```

---

## Combining with Other Aggregations

### avg with by

```promql
# Average by handler
avg by (handler) (prometheus_tsdb_head_series)
```

### count with by

```promql
# Count series by handler
count by (handler) (prometheus_http_requests_total)
```

### topk with by

```promql
# Top handlers by total requests
topk(5, sum by (handler) (prometheus_http_requests_total))
```

---

## Without Examples

### Without Instance

```promql
# Sum without instance (useful when instance is irrelevant)
sum without (instance) (prometheus_http_requests_total)
```

### Without Handler

```promql
# Sum without handler
sum without (handler) (prometheus_http_requests_total)
```

---

## Practical Use Cases

### Dashboard: Requests by Method

```promql
sum by (method) (rate(prometheus_http_requests_total[5m]))
```

### Dashboard: Error Rate by Status

```promql
# Filter to 4xx and 5xx only
sum by (status) (rate(prometheus_http_requests_total{status=~"4..|5.."}[5m]))
```

### Dashboard: Top Endpoints

```promql
topk(10, sum by (handler) (prometheus_http_requests_total))
```

---

## Practice Exercises

### Exercise 1: Group by Method

```promql
sum by (method) (prometheus_http_requests_total)
```

### Exercise 2: Group by Status

```promql
sum by (status) (prometheus_http_requests_total)
```

### Exercise 3: Group by Handler

```promql
sum by (handler) (prometheus_http_requests_total)
```

### Exercise 4: Group by Multiple

```promql
sum by (method, status) (prometheus_http_requests_total)
```

### Exercise 5: Rate by Group

```promql
sum by (method) (rate(prometheus_http_requests_total[5m]))
```

### Exercise 6: Top Groups

```promql
topk(3, sum by (handler) (prometheus_http_requests_total))
```

---

## Summary

- `by (label)` - Group by specified labels only
- `without (label)` - Group by all labels except specified
- Combine with `sum`, `avg`, `count`, `topk`, etc.
- Multiple labels: `by (label1, label2)`

---

## What's Next?

Congratulations! You've completed Day 2 - PromQL Queries.

Next steps:
- Day 3: Alerting & Notifications
- Day 4: Recording Rules
- Day 5: Grafana Integration

---

## References

- PromQL Aggregation: https://prometheus.io/docs/prometheus/latest/querying/aggregations/
