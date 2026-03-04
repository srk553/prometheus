#!/bin/bash

# Step 3: Alertmanager Commands
# This script contains all commands needed for this step

echo "=== Alertmanager Commands ==="
echo ""

# Start all services
echo "1. Start Prometheus and Alertmanager:"
echo "   docker compose up -d"
echo ""

# Check logs
echo "2. Check Alertmanager logs:"
echo "   docker compose logs -f alertmanager"
echo ""

# Check Alertmanager status
echo "3. Check Alertmanager status:"
echo "   curl http://localhost:9093/api/v2/status"
echo ""

# Stop all services
echo "4. Stop all services:"
echo "   docker compose down"
echo ""

# Reload Alertmanager config
echo "5. Reload Alertmanager configuration:"
echo "   curl -X POST http://localhost:9093/-/reload"
echo ""

# Check Prometheus -> Alertmanager connection
echo "6. Verify Prometheus can reach Alertmanager:"
echo "   docker exec prometheus wget -qO- http://alertmanager:9093/-/healthy"
echo ""

# List active alerts in Alertmanager
echo "7. List alerts in Alertmanager:"
echo "   curl http://localhost:9093/api/v2/alerts"
echo ""

# Validate Alertmanager config
echo "8. Validate Alertmanager configuration:"
echo "   docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml"
echo ""

# Test alert (requires alertmanager to be running)
echo "9. Send a test alert to Alertmanager:"
echo "   curl -X POST http://localhost:9093/api/v2/alerts -H 'Content-Type: application/json' -d '[{\"labels\":{\"alertname\":\"TestManual\"}}]'"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo "Starting Prometheus and Alertmanager..."
    docker compose up -d
    ;;
  stop)
    echo "Stopping all services..."
    docker compose down
    ;;
  logs)
    echo "Showing Alertmanager logs..."
    docker compose logs -f alertmanager
    ;;
  reload)
    echo "Reloading Alertmanager..."
    curl -X POST http://localhost:9093/-/reload
    ;;
  status)
    echo "Checking Alertmanager status..."
    curl -s http://localhost:9093/api/v2/status | python3 -m json.tool 2>/dev/null || curl -s http://localhost:9093/api/v2/status
    ;;
  alerts)
    echo "Fetching alerts from Alertmanager..."
    curl -s http://localhost:9093/api/v2/alerts | python3 -m json.tool 2>/dev/null || curl -s http://localhost:9093/api/v2/alerts
    ;;
  validate)
    echo "Validating Alertmanager config..."
    docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml
    ;;
  test)
    echo "Sending test alert..."
    curl -X POST http://localhost:9093/api/v2/alerts -H 'Content-Type: application/json' -d '[{"labels":{"alertname":"TestManual","severity":"info"},"annotations":{"summary":"Manual test alert"}}]'
    ;;
  *)
    echo "Usage: $0 {start|stop|logs|reload|status|alerts|validate|test}"
    ;;
esac
