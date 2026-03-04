#!/bin/bash

# Step 5: Webhook Integration Commands
# This script contains all commands needed for this step

echo "=== Webhook Integration Commands ==="
echo ""

# IMPORTANT: Update webhook URL first!
echo "⚠️  IMPORTANT: Before running these commands:"
echo "   1. Edit alertmanager/alertmanager.yml"
echo "   2. Replace 'YOUR_WEBHOOK_ID' with your actual webhook ID"
echo "   3. Save the file"
echo ""

# Start or restart all services
echo "1. Start all services:"
echo "   docker compose up -d"
echo ""

# Restart only Alertmanager (after config change)
echo "2. Restart Alertmanager (after updating config):"
echo "   docker compose restart alertmanager"
echo ""

# Reload Alertmanager config
echo "3. Reload Alertmanager configuration:"
echo "   curl -X POST http://localhost:9093/-/reload"
echo ""

# Check Alertmanager config
echo "4. Check current Alertmanager configuration:"
echo "   curl http://localhost:9093/api/v1/status | grep -A 20 receivers"
echo ""

# Test webhook manually
echo "5. Test webhook manually (replace YOUR_WEBHOOK_ID):"
echo "   curl -X POST -H 'Content-Type: application/json' \\"
echo "        -d '{\"text\":\"Manual webhook test\"}' \\"
echo "        http://localhost:8065/hooks/YOUR_WEBHOOK_ID"
echo ""

# Send test alert to Alertmanager
echo "6. Send test alert to Alertmanager:"
echo "   curl -X POST http://localhost:9093/api/v1/alerts \\"
echo "        -H 'Content-Type: application/json' \\"
echo "        -d '[{\"labels\":{\"alertname\":\"WebhookTest\",\"severity\":\"info\"},\"annotations\":{\"summary\":\"Testing webhook integration\"}}]'"
echo ""

# Check Alertmanager logs
echo "7. Check Alertmanager logs for webhook errors:"
echo "   docker compose logs -f alertmanager | grep -i webhook"
echo ""

# Check what webhooks Alertmanager has sent
echo "8. Check Alertmanager alerts status:"
echo "   curl http://localhost:9093/api/v1/alerts"
echo ""

# View Prometheus alerts that should be firing
echo "9. View Prometheus alerts page:"
echo "   Open: http://localhost:9090/alerts"
echo ""

# Stop all services
echo "10. Stop all services:"
echo "   docker compose down"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo "Starting all services..."
    docker compose up -d
    echo ""
    echo "Remember to:"
    echo "  1. Update YOUR_WEBHOOK_ID in alertmanager.yml"
    echo "  2. Restart Alertmanager: docker compose restart alertmanager"
    ;;
  restart)
    echo "Restarting Alertmanager..."
    docker compose restart alertmanager
    ;;
  reload)
    echo "Reloading Alertmanager configuration..."
    curl -X POST http://localhost:9093/-/reload
    ;;
  test-webhook)
    if [ -z "$2" ]; then
      echo "Usage: $0 test-webhook <webhook-url>"
      echo "Example: $0 test-webhook http://localhost:8065/hooks/abc123"
    else
      echo "Testing webhook: $2"
      curl -X POST -H 'Content-Type: application/json' \
           -d '{"text":"🧪 Webhook integration test from command line"}' \
           "$2"
      echo ""
      echo "Check your Mattermost channel for the test message!"
    fi
    ;;
  test-alert)
    echo "Sending test alert to Alertmanager..."
    curl -X POST http://localhost:9093/api/v1/alerts \
         -H 'Content-Type: application/json' \
         -d '[{"labels":{"alertname":"WebhookTest","severity":"info"},"annotations":{"summary":"Testing Mattermost webhook integration","description":"This is a test alert to verify the webhook is working"}}]'
    echo ""
    echo "Check:"
    echo "  1. Alertmanager UI: http://localhost:9093"
    echo "  2. Mattermost channel for the alert"
    ;;
  logs)
    echo "Showing Alertmanager logs..."
    docker compose logs -f alertmanager
    ;;
  status)
    echo "Checking webhook status..."
    curl -s http://localhost:9093/api/v1/status | python3 -m json.tool 2>/dev/null || curl -s http://localhost:9093/api/v1/status
    ;;
  validate)
    echo "Validating Alertmanager config..."
    docker exec alertmanager amtool check-config /etc/alertmanager/alertmanager.yml
    ;;
  *)
    echo "Usage: $0 {start|restart|reload|test-webhook <url>|test-alert|logs|status|validate}"
    ;;
esac
