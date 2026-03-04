#!/bin/bash

# Step 2: Alert Rules Commands
# This script contains all commands needed for this step

echo "=== Alert Rules Commands ==="
echo ""

# Start Prometheus with alert rules
echo "1. Start Prometheus with alert rules:"
echo "   docker compose up -d"
echo ""

# Check if rules are loaded
echo "2. Check loaded rules:"
echo "   curl http://localhost:9090/api/v1/rules"
echo ""

# View alerts status
echo "3. View alerts status:"
echo "   curl http://localhost:9090/api/v1/alerts"
echo ""

# Reload rules without restart
echo "4. Reload configuration after rule changes:"
echo "   curl -X POST http://localhost:9090/-/reload"
echo ""

# Test a PromQL query manually
echo "5. Test the TestAlert query:"
echo "   curl 'http://localhost:9090/api/v1/query?query=vector(1)'"
echo ""

# Test CPU query
echo "6. Test CPU usage query:"
echo "   curl 'http://localhost:9090/api/v1/query?query=100+-+(avg+by+(instance)+(rate(node_cpu_seconds_total{mode%3D%22idle%22}[5m]))+*+100)'"
echo ""

# Stop Prometheus
echo "7. Stop Prometheus:"
echo "   docker compose down"
echo ""

# View rule file syntax
echo "8. Validate rule file syntax:"
echo "   docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo "Starting Prometheus with alert rules..."
    docker compose up -d
    ;;
  stop)
    echo "Stopping Prometheus..."
    docker compose down
    ;;
  reload)
    echo "Reloading configuration..."
    curl -X POST http://localhost:9090/-/reload
    ;;
  rules)
    echo "Fetching rules..."
    curl -s http://localhost:9090/api/v1/rules | python3 -m json.tool 2>/dev/null || curl -s http://localhost:9090/api/v1/rules
    ;;
  alerts)
    echo "Fetching alerts..."
    curl -s http://localhost:9090/api/v1/alerts | python3 -m json.tool 2>/dev/null || curl -s http://localhost:9090/api/v1/alerts
    ;;
  validate)
    echo "Validating rule syntax..."
    docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml
    ;;
  *)
    echo "Usage: $0 {start|stop|reload|rules|alerts|validate}"
    ;;
esac
