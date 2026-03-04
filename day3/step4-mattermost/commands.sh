#!/bin/bash

# Step 4: Mattermost Commands
# This script contains all commands needed for this step

echo "=== Mattermost Commands ==="
echo ""

# Start all services
echo "1. Start all services (Prometheus + Alertmanager + Mattermost + PostgreSQL):"
echo "   docker compose up -d"
echo ""

# Check if Mattermost is ready
echo "2. Wait for Mattermost to be ready (check logs):"
echo "   docker compose logs -f mattermost"
echo ""
echo "   Look for: 'Server is listening on :8065'"
echo ""

# Stop all services
echo "3. Stop all services:"
echo "   docker compose down"
echo ""

# Stop and remove volumes (WARNING: deletes all data!)
echo "4. Stop and remove ALL data (use with caution!):"
echo "   docker compose down -v"
echo ""

# Check Mattermost health
echo "5. Check Mattermost health:"
echo "   curl http://localhost:8065/api/v4/system/ping"
echo ""

# Test webhook (after webhook is created)
echo "6. Test webhook (replace WEBHOOK_URL with actual URL):"
echo "   curl -X POST -H 'Content-Type: application/json' \\"
echo "        -d '{\"text\":\"Test message from webhook\"}' \\"
echo "        http://localhost:8065/hooks/YOUR_WEBHOOK_ID"
echo ""

# Check logs
echo "7. Check specific service logs:"
echo "   docker compose logs mattermost"
echo "   docker compose logs postgres"
echo ""

# List webhooks (requires admin token - advanced)
echo "8. List webhooks via API (requires authentication):"
echo "   curl -H 'Authorization: Bearer YOUR_TOKEN' \\"
echo "        http://localhost:8065/api/v4/hooks/incoming"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo "Starting all services..."
    docker compose up -d
    echo ""
    echo "Mattermost is starting... This may take 1-2 minutes."
    echo "Watch logs with: $0 logs"
    ;;
  stop)
    echo "Stopping all services..."
    docker compose down
    ;;
  stop-clean)
    echo "Stopping all services and removing data..."
    read -p "Are you sure? This will DELETE all Mattermost data! [y/N] " confirm
    if [[ $confirm == [yY] ]]; then
      docker compose down -v
    else
      echo "Cancelled."
    fi
    ;;
  logs)
    docker compose logs -f mattermost
    ;;
  logs-all)
    docker compose logs -f
    ;;
  status)
    echo "Checking Mattermost status..."
    curl -s http://localhost:8065/api/v4/system/ping | python3 -m json.tool 2>/dev/null || curl -s http://localhost:8065/api/v4/system/ping
    ;;
  test-webhook)
    if [ -z "$2" ]; then
      echo "Usage: $0 test-webhook <webhook-url>"
      echo "Example: $0 test-webhook http://localhost:8065/hooks/abc123"
    else
      echo "Testing webhook: $2"
      curl -X POST -H 'Content-Type: application/json' \
           -d '{"text":"🧪 Test message from command line"}' \
           "$2"
    fi
    ;;
  *)
    echo "Usage: $0 {start|stop|stop-clean|logs|logs-all|status|test-webhook <url>}"
    ;;
esac
