# Day 2 Labs: PromQL Queries

## Overview

Welcome to Day 2 of the Prometheus course! These labs will teach you PromQL (Prometheus Query Language) - the powerful language used to query and analyze metrics in Prometheus.

## What You'll Learn

- Understand the four core metric types in Prometheus
- Write basic PromQL queries
- Use time range functions to analyze data over periods
- Calculate rates of change with derivative functions
- Aggregate and transform data with aggregation operators
- Group and filter results using labels

## Prerequisites

Before starting, ensure you have:

- Completed Day 1 labs (Prometheus installation)
- Docker installed and running
- Basic understanding of Prometheus concepts

## Lab Structure

This lab is divided into six steps:

### Step 1: Metric Types
Learn about the four core metric types that Prometheus supports:
- Counters (always increasing)
- Gauges (can go up and down)
- Histograms (distribution buckets)
- Summaries (quantile-based)

### Step 2: Basic Queries
Master the fundamentals of PromQL:
- Instant queries
- Filtering by labels
- Regular expression matching
- Boolean operators

### Step 3: Time Range Functions
Aggregate data over time ranges:
- `sum_over_time()` - Sum of all values
- `avg_over_time()` - Average over time
- `min_over_time()` / `max_over_time()` - Min/max values
- `count_over_time()` - Number of samples
- `stddev_over_time()` - Standard deviation

### Step 4: Rate & Derivative Functions
Calculate rates of change:
- `rate()` - Per-second rate for counters
- `irate()` - Instant rate
- `increase()` - Total increase over time
- `deriv()` - Per-second derivative for gauges
- `delta()` - Difference between first and last value

### Step 5: Aggregations
Aggregate across multiple time series:
- `sum`, `avg`, `min`, `max`
- `count` - Count number of series
- `topk` / `bottomk` - Top/bottom k values
- `stddev`, `stdvar` - Statistical functions

### Step 6: Group By Queries
Group and filter using labels:
- `by` - Group by specific labels
- `without` - Exclude specific labels
- Multiple label grouping
- Combining with aggregations

## Quick Start

### Start Prometheus

```bash
cd day2
docker compose up -d
```

Wait a few seconds for Prometheus to start, then access the UI:

```
http://localhost:9090
```

### Navigate Between Steps

```bash
# Step 1: Metric Types
cd step1-metric-types
cat README.md

# Step 2: Basic Queries
cd ../step2-basic-queries
cat README.md

# And so on...
```

## Service URLs

| Service | URL | Port |
|---------|-----|------|
| Prometheus | http://localhost:9090 | 9090 |

## Metrics Available

Since we're using only Prometheus (no exporters), we'll query Prometheus's built-in self-monitoring metrics:


| Metric | Type | Description |
|--------|------|-------------|
| `up` | Gauge | Target availability (1=up, 0=down) |
| `prometheus_http_requests_total` | Counter | Total HTTP requests to Prometheus |
| `prometheus_tsdb_head_series` | Gauge | Number of time series in memory |
| `prometheus_tsdb_head_samples` | Gauge | Number of samples in memory |
| `process_resident_memory_bytes` | Gauge | Prometheus memory usage |
| `process_cpu_seconds_total` | Counter | CPU time used |
| `scrape_duration_seconds` | Gauge | Last scrape duration |
| `scrape_samples_scraped` | Gauge | Samples scraped in last scrape |

## Architecture Overview

```
┌─────────────────────────────────────┐
│         Prometheus                  │
│                                     │
│  ┌─────────────────────────────┐   │
│  │   Self-Monitoring Metrics   │   │
│  │   - http_requests_total     │   │
│  │   - tsdb_head_series        │   │
│  │   - process_memory_bytes    │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │   PromQL Engine             │   │
│  │   - Queries                 │   │
│  │   - Aggregations            │   │
│  │   - Functions               │   │
│  └─────────────────────────────┘   │
└─────────────────────────────────────┘
              │
              ▼
       http://localhost:9090
```

## Testing Your Queries

1. Open Prometheus UI at http://localhost:9090
2. Go to the "Graph" tab
3. Enter your PromQL query in the expression input
4. Press Enter or click Execute
5. Switch between "Table" and "Graph" tabs to view results

## Cleanup

To stop Prometheus:

```bash
docker compose down
```

To remove all data:

```bash
docker compose down -v
```

## What's Next?

After completing Day 2:

- Day 3: Alerting & Notifications
- Day 4: Recording Rules & Performance
- Day 5: Grafana Integration

## Support

- PromQL Docs: https://prometheus.io/docs/prometheus/latest/querying/basics/
- Prometheus Docs: https://prometheus.io/docs/
