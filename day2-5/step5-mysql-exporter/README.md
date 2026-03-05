# Step 5: MySQL Exporter

## Overview

MySQL Exporter exposes metrics from MySQL/MariaDB databases. It provides query counts, connection states, InnoDB metrics, and performance indicators.

## Learning Objectives

- Query connection metrics
- Query query statistics
- Query InnoDB metrics
- Monitor database performance

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Wait 30-60 seconds for MySQL to initialize, then access:

- **Prometheus**: http://localhost:9090
- **MySQL**: localhost:3306 (root/rootpassword)
- **MySQL Exporter**: http://localhost:9104/metrics

---

## MySQL Exporter Metrics Overview

The exporter provides hundreds of MySQL metrics:

- Global status counters
- InnoDB metrics
- Slave replication metrics
- Table statistics

---

## Connection Metrics

### mysql_global_status_threads_connected

Current connections.

```promql
# Currently connected threads
mysql_global_status_threads_connected
```

---

### mysql_global_status_threads_running

Running queries.

```promql
# Running queries
mysql_global_status_threads_running
```

---

### mysql_global_status_max_used_connections

Max connections used.

```promql
# Max used connections
mysql_global_status_max_used_connections
```

---

### mysql_global_status_connection_errors_total

Connection errors.

```promql
# Connection errors
mysql_global_status_connection_errors_total
```

---

## Query Metrics

### mysql_global_status_queries

Total queries executed.

```promql
# Total queries
mysql_global_status_queries
```

---

### Query Rate

```promql
# Queries per second
rate(mysql_global_status_queries[5m])
```

---

### mysql_global_status_slow_queries

Slow queries (counter).

```promql
# Slow queries
mysql_global_status_slow_queries
```

---

### Slow Query Rate

```promql
# Slow queries per second
rate(mysql_global_status_slow_queries[5m])
```

---

## Transaction Metrics

### mysql_global_status_com_commit

Committed transactions.

```promql
# Commits
mysql_global_status_com_commit

# Commit rate
rate(mysql_global_status_com_commit[5m])
```

---

### mysql_global_status_com_rollback

Rolled back transactions.

```promql
# Rollbacks
mysql_global_status_com_rollback
```

---

## InnoDB Metrics

### mysql_innodb_buffer_pool_bytes_data

InnoDB buffer pool usage.

```promql
# Buffer pool used
mysql_innodb_buffer_pool_bytes_data
```

---

### mysql_innodb_buffer_pool_size

InnoDB buffer pool size.

```promql
# Buffer pool size
mysql_innodb_buffer_pool_size
```

---

### Buffer Pool Usage Percentage

```promql
# Buffer pool usage %
mysql_innodb_buffer_pool_bytes_data / mysql_innodb_buffer_pool_size * 100
```

---

### mysql_innodb_rows_inserted

Rows inserted.

```promql
# Rows inserted
mysql_innodb_rows_inserted

# Insert rate
rate(mysql_innodb_rows_inserted[5m])
```

---

### mysql_innodb_rows_read

Rows read.

```promql
# Rows read
mysql_innodb_rows_read

# Read rate
rate(mysql_innodb_rows_read[5m])
```

---

## Table Statistics

### mysql_global_status_opened_tables

Tables opened.

```promql
# Opened tables
mysql_global_status_opened_tables
```

---

### mysql_global_status_open_tables

Currently open tables.

```promql
# Open tables
mysql_global_status_open_tables
```

---

## Table Lock Metrics

### mysql_global_status_table_locks_immediate

Immediate table locks.

```promql
# Immediate locks
mysql_global_status_table_locks_immediate
```

---

### mysql_global_status_table_locks_waited

Waited table locks.

```promql
# Waited locks
mysql_global_status_table_locks_waited
```

---

### Lock Wait Ratio

```promql
# Lock wait ratio
rate(mysql_global_status_table_locks_waited[5m]) / rate(mysql_global_status_table_locks_immediate[5m]) * 100
```

---

## Common Queries

### Connection Usage

```promql
# Connections as % of max
mysql_global_status_threads_connected / mysql_global_variable_max_connections * 100
```

---

### Queries Per Second

```promql
# Overall QPS
rate(mysql_global_status_queries[5m])
```

---

### Slow Query Percentage

```promql
# Slow query %
rate(mysql_global_status_slow_queries[5m]) / rate(mysql_global_status_queries[5m]) * 100
```

---

### InnoDB Buffer Pool Usage

```promql
# Buffer pool %
mysql_innodb_buffer_pool_bytes_data / mysql_innodb_buffer_pool_size * 100
```

---

## Generating MySQL Activity

Generate some queries by accessing the exporter (it runs queries):

```bash
# The exporter queries MySQL periodically
# You can also make direct queries
docker exec -it mysql mysql -uroot -prootpassword -e "SELECT * FROM mysql.user;" 2>/dev/null || true

# Create some activity
docker exec -it mysql mysql -uroot -prootpassword -e "CREATE DATABASE IF NOT EXISTS test;" 2>/dev/null || true
docker exec -it mysql mysql -uroot -prootpassword -e "USE test; CREATE TABLE IF NOT EXISTS items (id INT, name VARCHAR(50));" 2>/dev/null || true
```

Then query:

```promql
rate(mysql_global_status_queries[1m])
```

---

## Practice Exercises

### Exercise 1: Connections

Query current connections:

```promql
mysql_global_status_threads_connected
```

### Exercise 2: Query Rate

Query queries per second:

```promql
rate(mysql_global_status_queries[5m])
```

### Exercise 3: Slow Queries

Query slow query rate:

```promql
rate(mysql_global_status_slow_queries[5m])
```

### Exercise 4: Buffer Pool

Query buffer pool usage:

```promql
mysql_innodb_buffer_pool_bytes_data / mysql_innodb_buffer_pool_size * 100
```

### Exercise 5: Connections Max

Query max connections:

```promql
mysql_global_variable_max_connections
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `mysql_global_status_threads_connected` | Gauge | Connected threads |
| `mysql_global_status_threads_running` | Gauge | Running queries |
| `mysql_global_status_queries` | Counter | Total queries |
| `mysql_global_status_slow_queries` | Counter | Slow queries |
| `mysql_global_status_com_commit` | Counter | Commits |
| `mysql_global_status_com_rollback` | Counter | Rollbacks |
| `mysql_innodb_buffer_pool_bytes_data` | Gauge | Buffer pool used |
| `mysql_innodb_buffer_pool_size` | Gauge | Buffer pool size |
| `mysql_innodb_rows_inserted` | Counter | Rows inserted |
| `mysql_innodb_rows_read` | Counter | Rows read |
| `mysql_global_status_open_tables` | Gauge | Open tables |

---

## What's Next?

Proceed to **Step 6: cAdvisor** to learn about container metrics.

---

## References

- MySQL Exporter: https://github.com/prometheus/mysqld_exporter
- MySQL Global Status: https://dev.mysql.com/doc/refman/8.0/en/server-status-variables.html
