# Step 2: Prometheus with Docker

## Overview

In this step, you'll install and run Prometheus using Docker containers. Docker provides an easy way to get Prometheus up and running quickly without manual installation.

## Learning Objectives

- Install and configure Docker (if not already installed)
- Run Prometheus as a Docker container
- Access the Prometheus web UI
- Understand basic Docker commands for managing Prometheus

## Prerequisites

Before starting, ensure you've completed Step 1 and have:

- Docker installed and running
- At least 2GB RAM available
- Docker Compose installed

Check your Docker installation:

```bash
docker --version
docker compose version
```

If Docker is not installed, install it now:

```bash
# Update package index
sudo apt-get update

# Install Docker
sudo apt-get install -y docker.io docker-compose-v2

# Start Docker
sudo systemctl start docker

# Enable Docker on boot
sudo systemctl enable docker

# Add your user to docker group
sudo usermod -aG docker $USER

# Log out and log back in, or run:
newgrp docker
```

## Running Prometheus

### Option 1: Using Docker Run (Quick Start)

The simplest way to run Prometheus with Docker:

```bash
docker run \
  --name prometheus \
  -d \
  -p 9090:9090 \
  prom/prometheus:latest \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/prometheus \
  --web.console.libraries=/usr/share/prometheus/console_libraries \
  --web.console.templates=/usr/share/prometheus/consoles \
  --web.enable-lifecycle
```

Let's break down this command:

| Flag | Description |
|------|-------------|
| `--name prometheus` | Assign a name to the container |
| `-d` | Run in detached mode (background) |
| `-p 9090:9090` | Map host port 9090 to container port 9090 |
| `prom/prometheus:latest` | Use the official Prometheus image |
| `--config.file` | Path to Prometheus configuration |
| `--storage.tsdb.path` | Where to store time-series data |
| `--web.enable-lifecycle` | Enable config reload via HTTP |

### Option 2: Using Docker Compose (Recommended)

Docker Compose is better for managing multi-container setups. Create a `docker-compose.yml` file:

```bash
cd step2-docker
```

Then create the file with this content:

```yaml
version: "3.9"

services:
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
    command:
      - "--config.file=/etc/prometheus/prometheus.yml"
      - "--storage.tsdb.path=/prometheus"
      - "--web.console.libraries=/usr/share/prometheus/console_libraries"
      - "--web.console.templates=/usr/share/prometheus/consoles"
      - "--web.enable-lifecycle"
    networks:
      - monitoring
    restart: unless-stopped

networks:
  monitoring:
    driver: bridge
```

Save this as `docker-compose.yml` in the `step2-docker` folder.

Now start Prometheus:

```bash
docker compose up -d
```

## Creating Prometheus Configuration

Create the configuration file `prometheus/prometheus.yml`:

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
```

This configuration tells Prometheus to:
- Scrape itself every 15 seconds
- Evaluate rules every 15 seconds
- Monitor the target at localhost:9090 (itself)

## Verifying Prometheus is Running

### Check Container Status

```bash
docker ps
```

You should see a container named "prometheus" running.

### Check Container Logs

```bash
docker logs prometheus
```

Look for messages indicating Prometheus started successfully.

### Check Prometheus Health

```bash
curl http://localhost:9090/-/healthy
```

Should return: `Prometheus is Healthy.`

### Check Prometheus Readiness

```bash
curl http://localhost:9090/-/ready
```

Should return: `Prometheus is Ready.`

## Accessing Prometheus Web UI

Open your web browser and navigate to:

```
http://localhost:9090
```

### Exploring the UI

1. **Home**: You'll see the Prometheus logo and version
2. **Graph**: Use PromQL to query metrics
3. **Status > Targets**: See all monitored targets (you should see Prometheus itself)
4. **Status > Configuration**: View the loaded configuration
5. **Status > Runtime Information**: See runtime stats

### Try a Simple Query

In the Expression input field on the Graph page, enter:

```
up
```

This is a built-in metric that shows whether each target is up (1) or down (0). Press Execute, then switch to the "Graph" tab to see the result.

Try more queries:

```promql
# Prometheus build information
prometheus_build_info

# Number of active targets
prometheus_target_scrape_pool_exceeded_target_limit

# Memory usage
process_resident_memory_bytes{job="prometheus"}
```

## Managing Prometheus

### Reload Configuration

If you modify `prometheus.yml`, reload without restarting:

```bash
curl -X POST http://localhost:9090/-/reload
```

Or restart the container:

```bash
docker compose restart prometheus
```

### View Configuration

```bash
docker exec prometheus cat /etc/prometheus/prometheus.yml
```

### Access Container Shell (if needed)

```bash
docker exec -it prometheus sh
```

### Check Targets via API

```bash
curl http://localhost:9090/api/v1/targets | jq
```

## Common Tasks

### Start Prometheus

```bash
docker compose up -d
```

### Stop Prometheus

```bash
docker compose down
```

### Restart Prometheus

```bash
docker compose restart
```

### View Logs

```bash
docker compose logs -f prometheus
```

### Update Prometheus Image

```bash
docker compose pull
docker compose up -d
```

## Cleanup

To stop and remove the Prometheus container:

```bash
docker compose down
```

To also remove the data volume:

```bash
docker compose down -v
```

To remove the Docker image:

```bash
docker rmi prom/prometheus:latest
```

## Troubleshooting

### Container won't start

Check logs for errors:

```bash
docker logs prometheus
```

Common issues:
- Port 9090 already in use: `lsof -i :9090`
- Invalid configuration: Check YAML syntax

### Prometheus shows "UNAVAILABLE"

Wait a few seconds for Prometheus to start scraping. Check targets:

```bash
curl http://localhost:9090/api/v1/targets
```

### Can't access localhost:9090

Check if the container is running:

```bash
docker ps
```

Check the port mapping:

```bash
docker port prometheus
```

## What's Next?

Congratulations! You now have Prometheus running in Docker.

Proceed to **Step 3** to learn how to deploy Prometheus to Kubernetes using Minikube.

## References

- Prometheus Docker Image: https://github.com/prometheus/prometheus/tree/main/docker
- Prometheus Configuration: https://prometheus.io/docs/prometheus/latest/configuration/configuration/
- Docker Compose Docs: https://docs.docker.com/compose/
