# Step 1: Prometheus Binary Installation

## Overview

In this step, you'll install Prometheus directly as a binary on your Linux system. This gives you a deeper understanding of how Prometheus works under the hood and is useful for production deployments where you need direct access to the Prometheus process.

## Learning Objectives

- Download and install Prometheus binary
- Create a dedicated Prometheus user (security best practice)
- Configure Prometheus with a basic configuration file
- Run Prometheus as a systemd service
- Access the Prometheus web UI

## Prerequisites

- Linux system (Ubuntu 20.04+ or similar)
- sudo/root access
- At least 2GB RAM available

## Downloading Prometheus

### Determine Your System Architecture

```bash
uname -m
```

- `x86_64` = 64-bit Intel/AMD (most common)
- `arm64` = 64-bit ARM (e.g., Raspberry Pi 4)

### Download the Latest Prometheus

```bash
# Navigate to your home or temporary directory
cd ~

# Download the latest Prometheus archive
curl -LO https://github.com/prometheus/prometheus/releases/download/v2.52.0/prometheus-2.52.0.linux-amd64.tar.gz
```

To find the latest version, visit: https://github.com/prometheus/prometheus/releases

### Extract the Archive

```bash
tar xvf prometheus-2.52.0.linux-amd64.tar.gz
```

This creates a folder called `prometheus-2.52.0.linux-amd64` containing:

```
prometheus-2.52.0.linux-amd64/
├── consoles/          # Console templates
├── console_libraries/# Console library files
├── prometheus        # Main binary
├── promtool          # Configuration validation tool
└── LICENSE           # License file
```

### Explore the Prometheus Binary

```bash
cd prometheus-2.52.0.linux-amd64

# Check Prometheus version
./prometheus --version

# Check Prometheus build info
./prometheus --help
```

## Installing Prometheus

### Option 1: System-wide Installation (Recommended)

```bash
# Move binaries to system-wide location
sudo mv prometheus-2.52.0.linux-amd64/prometheus /usr/local/bin/prometheus
sudo mv prometheus-2.52.0.linux-amd64/promtool /usr/local/bin/promtool

# Move console files
sudo mv prometheus-2.52.0.linux-amd64/consoles /etc/prometheus/
sudo mv prometheus-2.52.0.linux-amd64/console_libraries /etc/prometheus/

# Create data directory
sudo mkdir -p /var/lib/prometheus
```

### Option 2: Local User Installation

If you don't have sudo access:

```bash
# Create local bin directory
mkdir -p ~/bin

# Move binaries
mv prometheus-2.52.0.linux-amd64/prometheus ~/bin/
mv prometheus-2.52.0.linux-amd64/promtool ~/bin/

# Move config files
mkdir -p ~/prometheus/config
mkdir -p ~/prometheus/data
mv prometheus-2.52.0.linux-amd64/consoles ~/prometheus/config/
mv prometheus-2.52.0.linux-amd64/console_libraries ~/prometheus/config/

# Add to PATH (add to ~/.bashrc or ~/.zshrc)
export PATH=$PATH:$HOME/bin
```

This guide assumes system-wide installation (Option 1).

## Creating Prometheus User (Security Best Practice)

For production, run Prometheus as a non-root user:

```bash
# Create a dedicated prometheus user
sudo useradd --no-create-home --shell /bin/false prometheus

# Set ownership of directories
sudo chown -R prometheus:prometheus /var/lib/prometheus
sudo chown -R prometheus:prometheus /etc/prometheus/consoles
sudo chown -R prometheus:prometheus /etc/prometheus/console_libraries
```

## Creating Configuration File

Create the Prometheus configuration file:

```bash
sudo nano /etc/prometheus/prometheus.yml
```

Add the following basic configuration:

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
- Monitor itself at localhost:9090

### Validate Configuration

```bash
# Check if configuration is valid
sudo promtool check config /etc/prometheus/prometheus.yml
```

## Running Prometheus

### Test Run (Foreground)

First, test that Prometheus starts correctly:

```bash
sudo -u prometheus /usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/var/lib/prometheus \
  --web.console.libraries=/etc/prometheus/console_libraries \
  --web.console.templates=/etc/prometheus/consoles \
  --web.enable-lifecycle
```

Press `Ctrl+C` to stop.

### Run as Systemd Service (Recommended)

Create a systemd service file:

```bash
sudo nano /etc/systemd/system/prometheus.service
```

Add the following content:

```ini
[Unit]
Description=Prometheus Time Series Database
Documentation=https://prometheus.io/docs/
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/var/lib/prometheus \
  --web.console.libraries=/etc/prometheus/console_libraries \
  --web.console.templates=/etc/prometheus/consoles \
  --web.enable-lifecycle \
  --storage.tsdb.retention.time=15d \
  --log.level=info

Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

### Enable and Start Prometheus

```bash
# Reload systemd
sudo systemctl daemon-reload

# Enable Prometheus to start on boot
sudo systemctl enable prometheus

# Start Prometheus
sudo systemctl start prometheus

# Check status
sudo systemctl status prometheus
```

## Verifying Prometheus is Running

### Check Service Status

```bash
sudo systemctl status prometheus
```

You should see "active (running)".

### Check Prometheus Process

```bash
ps aux | grep prometheus
```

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

1. **Home**: Prometheus logo and version
2. **Graph**: Use PromQL to query metrics
3. **Status > Targets**: See all monitored targets
4. **Status > Configuration**: View loaded configuration
5. **Status > Runtime Information**: See runtime stats

### Try Some Queries

In the Expression input field on the Graph page, try these:

```promql
# Is Prometheus up?
up

# Prometheus build information
prometheus_build_info

# Number of time series
prometheus_tsdb_head_series

# Memory usage
process_resident_memory_bytes{job="prometheus"}

# HTTP requests received
prometheus_http_requests_total
```

## Common Tasks

### Reload Configuration

If you modify `prometheus.yml`, reload without restarting:

```bash
sudo systemctl reload prometheus
```

Or send a HTTP request:

```bash
curl -X POST http://localhost:9090/-/reload
```

### View Logs

```bash
# View recent logs
sudo journalctl -u prometheus -n 50

# Follow logs in real-time
sudo journalctl -u prometheus -f
```

### Stop Prometheus

```bash
sudo systemctl stop prometheus
```

### Restart Prometheus

```bash
sudo systemctl restart prometheus
```

### Check Configuration

```bash
# View loaded configuration
curl http://localhost:9090/api/v1/status/config | jq

# Check targets
curl http://localhost:9090/api/v1/targets | jq
```

## Prometheus Directory Structure

After installation:

```
/etc/prometheus/
├── consoles/              # Console templates
├── console_libraries/    # Console library files
└── prometheus.yml        # Main configuration file

/var/lib/prometheus/      # Time-series data storage

/usr/local/bin/
├── prometheus           # Main binary
└── promtool             # Configuration tool
```

## Updating Prometheus

To upgrade to a newer version:

```bash
# Stop Prometheus
sudo systemctl stop prometheus

# Download new version
cd ~
curl -LO https://github.com/prometheus/prometheus/releases/download/vNEW_VERSION/prometheus-NEW_VERSION.linux-amd64.tar.gz
tar xvf prometheus-NEW_VERSION.linux-amd64.tar.gz

# Replace binary
sudo mv prometheus-NEW_VERSION.linux-amd64/prometheus /usr/local/bin/prometheus
sudo mv prometheus-NEW_VERSION.linux-amd64/promtool /usr/local/bin/promtool

# Update console files if needed
sudo mv prometheus-NEW_VERSION.linux-amd64/consoles /etc/prometheus/
sudo mv prometheus-NEW_VERSION.linux-amd64/console_libraries /etc/prometheus/

# Start Prometheus
sudo systemctl start prometheus
```

## Cleanup

To remove Prometheus from your system:

```bash
# Stop and disable service
sudo systemctl stop prometheus
sudo systemctl disable prometheus

# Remove service file
sudo rm /etc/systemd/system/prometheus.service

# Reload systemd
sudo systemctl daemon-reload

# Remove binaries
sudo rm /usr/local/bin/prometheus
sudo rm /usr/local/bin/promtool

# Remove config and data
sudo rm -rf /etc/prometheus
sudo rm -rf /var/lib/prometheus

# Remove user (optional)
sudo userdel prometheus
```

## Troubleshooting

### Prometheus won't start

Check logs:

```bash
sudo journalctl -u prometheus -xe
```

Common issues:
- Configuration file syntax error
- Permission issues
- Port 9090 already in use

### Port already in use

```bash
# Check what's using port 9090
sudo lsof -i :9090

# Or
sudo netstat -tlnp | grep 9090
```

### Permission denied

Ensure prometheus user has access:

```bash
# Check ownership
ls -la /var/lib/prometheus
ls -la /etc/prometheus/prometheus.yml

# Fix ownership
sudo chown -R prometheus:prometheus /var/lib/prometheus
sudo chown prometheus:prometheus /etc/prometheus/prometheus.yml
```

## What's Next?

Now that Prometheus is installed as a binary:

- **Step 2**: Learn to run Prometheus using Docker containers
- **Step 3**: Deploy Prometheus to Kubernetes with Minikube

## References

- Prometheus Official Docs: https://prometheus.io/docs/prometheus/latest/installation/
- Prometheus GitHub: https://github.com/prometheus/prometheus
- Systemd Documentation: https://www.freedesktop.org/wiki/Software/systemd/
