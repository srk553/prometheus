# Step 1: Prometheus Setup

## Overview

In this step, we'll set up Prometheus - the core monitoring and alerting toolkit. Prometheus collects metrics from configured targets at given intervals, evaluates rule expressions, and can trigger alerts.

## What You'll Learn

- Prometheus architecture and components
- How to configure Prometheus using `prometheus.yml`
- Running Prometheus in a Docker container
- Accessing the Prometheus web UI

## Prometheus Architecture

```
┌─────────────────┐
│   Prometheus    │
│  ┌───────────┐  │
│  │  Scraper  │──┼──► Targets (your apps/services)
│  └───────────┘  │
│  ┌───────────┐  │
│  │  Storage  │  │
│  └───────────┘  │
│  ┌───────────┐  │
│  │   Query   │◄─┼── User queries (PromQL)
│  └───────────┘  │
└─────────────────┘
```

## The /metrics Endpoint

Prometheus scrapes metrics from HTTP endpoints. By default, Prometheus itself exposes metrics at `/metrics`.

Example metrics format:
```
# HELP http_requests_total Total number of HTTP requests
# TYPE http_requests_total counter
http_requests_total{method="post",code="200"} 1027
```

## File Structure

```
step1-prometheus-setup/
├── README.md                 # This file
├── docker compose.yml        # Docker compose configuration
├── prometheus/
│   └── prometheus.yml        # Prometheus configuration
├── commands.sh               # Helper commands
└── verify.sh                 # Verification script
```

## Configuration Files Explained

### docker compose.yml

```yaml
version: "3.9"                          # Docker Compose file format version

services:                               # Define the services (containers) to run
  prometheus:                           # Name of our service
    image: prom/prometheus:latest       # Docker image to use (latest Prometheus)
    container_name: prometheus          # Container name (easier to reference)
    ports:                              # Port mappings (host:container)
      - "9090:9090"                     # Map host port 9090 to container port 9090
    volumes:                            # Mount files/directories from host to container
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
                                          # Mount prometheus.yml as read-only (:ro)
                                          # Container path: /etc/prometheus/prometheus.yml
    command:                            # Override default container command
      - "--config.file=/etc/prometheus/prometheus.yml"
                                          # Tell Prometheus where config file is
      - "--storage.tsdb.path=/prometheus"
                                          # Where to store time-series data
      - "--web.console.libraries=/usr/share/prometheus/console_libraries"
      - "--web.console.templates=/usr/share/prometheus/consoles"
      - "--web.enable-lifecycle"        # Allow reloading config via HTTP API
    networks:                           # Network configuration
      - monitoring                      # Connect to 'monitoring' network
    restart: unless-stopped             # Restart policy (unless manually stopped)

networks:                               # Define networks
  monitoring:                           # Network name
    driver: bridge                      # Use bridge network (isolated, with internet access)
```

**Line-by-line explanations:**

- `version: "3.9"` - Specifies the Docker Compose file format version
- `services:` - Begin defining containers/services
- `prometheus:` - Name this service 'prometheus'
- `image: prom/prometheus:latest` - Download and use the official Prometheus image
- `container_name: prometheus` - Give the container a fixed name (optional but helpful)
- `ports:` - Map network ports between host and container
- `"9090:9090"` - Access Prometheus on localhost:9090 (host) maps to container port 9090
- `volumes:` - Mount files from your computer into the container
- `./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro` - Mount your config file into the container at the location Prometheus expects it
  - `./prometheus/prometheus.yml` = path on your computer (relative)
  - `/etc/prometheus/prometheus.yml` = path inside container
  - `:ro` = read-only (container can't modify the file)
- `command:` - Override the default command that runs when container starts
- `"--config.file=/etc/prometheus/prometheus.yml"` - Tell Prometheus where to find its config
- `"--storage.tsdb.path=/prometheus"` - Directory inside container where metrics data is stored
- `"--web.console.libraries=/usr/share/prometheus/console_libraries"` - Path to console template library files (pre-built monitoring dashboards)
- `"--web.console.templates=/usr/share/prometheus/consoles"` - Path to console template files (HTML templates for custom views)
- `"--web.enable-lifecycle"` - Enable HTTP endpoint to reload configuration without restart
- `networks:` - Connect container to specific Docker network
- `monitoring:` - Use the 'monitoring' network we defined below
- `restart: unless-stopped` - If container crashes or system reboots, restart it automatically
- `networks:` (at bottom) - Define custom networks
- `monitoring:` - Create a network named 'monitoring'
- `driver: bridge` - Use bridge networking (containers can talk to each other, isolated from host)

### prometheus.yml

```yaml
global:                                 # Global configuration (applies to all jobs)
  scrape_interval: 15s                  # How often to scrape targets (15 seconds)
  evaluation_interval: 15s              # How often to evaluate alert rules (15 seconds)

scrape_configs:                         # Define what to monitor
  - job_name: 'prometheus'              # Name this monitoring job
    static_configs:                     # Static list of targets (hardcoded)
      - targets: ['localhost:9090']     # Monitor Prometheus itself on port 9090
```

**Line-by-line explanations:**

- `global:` - Begin global configuration section (settings apply everywhere unless overridden)
- `scrape_interval: 15s` - Check each target every 15 seconds for new metrics
  - 's' = seconds, 'm' = minutes, 'h' = hours
- `evaluation_interval: 15s` - Check alert rules every 15 seconds to see if they should fire
- `scrape_configs:` - Begin defining what Prometheus should monitor
- `- job_name: 'prometheus'` - Create a job named 'prometheus'
  - The `-` means this is a list item (array element)
  - 'prometheus' is just a name you choose
- `static_configs:` - Define targets that don't change (vs dynamic service discovery)
- `- targets: ['localhost:9090']` - List of hosts:ports to scrape
  - `localhost:9090` - Since Prometheus runs inside container, localhost means the container itself
  - Prometheus exposes its own metrics at port 9090
  - The brackets `[]` mean this is a list (can have multiple targets)

## Commands

### Start Prometheus
```bash
docker compose up -d
```

### Check Prometheus Logs
```bash
docker compose logs -f prometheus
```

### Stop Prometheus
```bash
docker compose down
```

### View Loaded Configuration
```bash
docker exec prometheus cat /etc/prometheus/prometheus.yml
```

### Reload Configuration (after changes)
```bash
curl -X POST http://localhost:9090/-/reload
```

### Check Targets Status
```bash
curl http://localhost:9090/api/v1/targets
```

### Verify Setup
```bash
./verify.sh
```

## Next Steps

After completing this step, you'll have Prometheus running and accessible. In Step 2, we'll add alert rules using PromQL queries.

## References

- Day 3 Slides: PromQL Fundamentals, Metric Types
- Prometheus Docs: https://prometheus.io/docs/
