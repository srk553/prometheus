#!/bin/bash

# Step 1: Prometheus Setup Commands
# This script contains all commands needed for this step

echo "=== Prometheus Setup Commands ==="
echo ""

# Start Prometheus
echo "1. Start Prometheus:"
echo "   docker compose up -d"
echo ""

# Check logs
echo "2. Check Prometheus logs:"
echo "   docker compose logs -f prometheus"
echo ""

# Stop Prometheus
echo "3. Stop Prometheus:"
echo "   docker compose down"
echo ""

# View Prometheus config
echo "4. View loaded configuration:"
echo "   docker exec prometheus cat /etc/prometheus/prometheus.yml"
echo ""

# Reload config without restart
echo "5. Reload configuration (after changes):"
echo "   curl -X POST http://localhost:9090/-/reload"
echo ""

# Check targets
echo "6. View targets status:"
echo "   curl http://localhost:9090/api/v1/targets"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo "Starting Prometheus..."
    docker compose up -d
    ;;
  stop)
    echo "Stopping Prometheus..."
    docker compose down
    ;;
  logs)
    docker compose logs -f prometheus
    ;;
  reload)
    curl -X POST http://localhost:9090/-/reload
    ;;
  *)
    echo "Usage: $0 {start|stop|logs|reload}"
    ;;
esac
