# Day 2.5 Labs: Exporter-Specific PromQL Queries

## Overview

Welcome to Day 2.5! This lab focuses on PromQL queries specific to different Prometheus exporters. Each exporter exposes unique metrics tailored to its purpose, and learning to query them is essential for real-world monitoring.

## What You'll Learn

- Query metrics from node-exporter (system metrics)
- Query metrics from nginx-exporter (web server)
- Query metrics from blackbox-exporter (probing)
- Query metrics from apache-exporter
- Query metrics from mysqld-exporter (database)
- Query metrics from cAdvisor (containers)
- Query metrics from snmp-exporter (network devices)

## Prerequisites

- Completed Day 1 & Day 2 labs
- Docker installed and running
- Basic understanding of PromQL (from Day 2)

## Lab Structure

Each step is self-contained with its own:
- `docker-compose.yml` - Service configuration
- `prometheus/prometheus.yml` - Prometheus scrape config
- `README.md` - Step instructions

### Steps

| Step | Exporter | Port |
|------|----------|------|
| 1 | Node Exporter | 9100 |
| 2 | Nginx Exporter | 9113 |
| 3 | Blackbox Exporter | 9115 |
| 4 | Apache Exporter | 9117 |
| 5 | MySQL Exporter | 9104 |
| 6 | cAdvisor | 8081 |
| 7 | SNMP Exporter | 9116 |

## Quick Start

Each step is independent. To start any step:

```bash
# Step 1: Node Exporter
cd day2-5/step1-node-exporter
docker compose up -d
# Wait 15 seconds, access Prometheus at http://localhost:9090

# Step 2: Nginx Exporter
cd day2-5/step2-nginx-exporter
docker compose up -d

# Step 3: Blackbox Exporter
cd day2-5/step3-blackbox-exporter
docker compose up -d

# Step 4: Apache Exporter
cd day2-5/step4-apache-exporter
docker compose up -d

# Step 5: MySQL Exporter
cd day2-5/step5-mysql-exporter
docker compose up -d

# Step 6: cAdvisor
cd day2-5/step6-cadvisor
docker compose up -d

# Step 7: SNMP Exporter
cd day2-5/step7-snmp-exporter
docker compose up -d
```

## Each Step Contains

```
step1-node-exporter/
├── docker-compose.yml       # Prometheus + Node Exporter
├── prometheus/
│   └── prometheus.yml     # Scrape config
└── README.md               # Instructions
```

## Accessing Prometheus

For each step:
- **Prometheus**: http://localhost:9090
- **Exporter metrics**: Check the step's port in the table above

## Cleanup

To stop services for any step:

```bash
# From the step directory
docker compose down
```

## What's Next?

After completing Day 2.5:

- Day 3: Alerting & Notifications
- Day 4: Recording Rules
- Day 5: Grafana Integration

## Support

- Prometheus Exporters: https://prometheus.io/docs/instrumenting/exporters/
- Node Exporter: https://github.com/prometheus/node_exporter
- Nginx Exporter: https://github.com/nginx/nginx-prometheus-exporter
- Blackbox Exporter: https://github.com/prometheus/blackbox_exporter
