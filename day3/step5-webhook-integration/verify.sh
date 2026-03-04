#!/bin/bash

# Verification script for Step 5: Webhook Integration

echo "=== Verifying Webhook Integration ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if all containers are running
echo "1. Checking if all containers are running..."
CONTAINERS=("prometheus" "alertmanager" "mattermost" "mattermost-db")
ALL_RUNNING=true

for container in "${CONTAINERS[@]}"; do
    if docker ps | grep -q "$container"; then
        echo -e "${GREEN}✓${NC} $container is running"
    else
        echo -e "${RED}✗${NC} $container is NOT running"
        ALL_RUNNING=false
    fi
done

if [ "$ALL_RUNNING" = false ]; then
    echo ""
    echo "Run: docker compose up -d"
    exit 1
fi
echo ""

# Check if webhook URL is configured
echo "2. Checking if webhook URL is configured..."
WEBHOOK_CONFIG=$(docker exec alertmanager cat /etc/alertmanager/alertmanager.yml 2>/dev/null)
if echo "$WEBHOOK_CONFIG" | grep -q "YOUR_WEBHOOK_ID"; then
    echo -e "${RED}✗${NC} Webhook URL not configured!"
    echo "   Edit alertmanager/alertmanager.yml"
    echo "   Replace 'YOUR_WEBHOOK_ID' with your actual webhook ID"
    exit 1
else
    echo -e "${GREEN}✓${NC} Webhook URL is configured"
fi
echo ""

# Check Alertmanager can parse config
echo "3. Checking Alertmanager configuration..."
CONFIG_STATUS=$(curl -s http://localhost:9093/api/v1/status 2>/dev/null | grep -o '"status":"success"' | wc -l)
if [ "$CONFIG_STATUS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Alertmanager configuration is valid"
else
    echo -e "${RED}✗${NC} Alertmanager configuration issue"
    echo "   Check logs: docker compose logs alertmanager"
fi
echo ""

# Check if 'mattermost' receiver exists
echo "4. Checking if 'mattermost' receiver is defined..."
RECEIVER=$(curl -s http://localhost:9093/api/v1/status 2>/dev/null | grep -o '"name":"mattermost"' | wc -l)
if [ "$RECEIVER" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} 'mattermost' receiver is defined"
else
    echo -e "${YELLOW}⚠${NC} 'mattermost' receiver not found (may use different name)"
fi
echo ""

# Check Mattermost is accessible from Alertmanager
echo "5. Checking network connectivity..."
if docker exec alertmanager wget -qO- http://mattermost:8065/api/v4/system/ping > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Alertmanager can reach Mattermost"
else
    echo -e "${YELLOW}⚠${NC} Could not verify network connectivity"
    echo "   This may be OK if Mattermost just started"
fi
echo ""

# Check if any alerts are in Alertmanager
echo "6. Checking for alerts in Alertmanager..."
ALERTS=$(curl -s http://localhost:9093/api/v1/alerts 2>/dev/null | grep -o '"labels"' | wc -l)
if [ "$ALERTS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Alertmanager has $ALERTS alert(s) to send"
    echo "   These should appear in Mattermost shortly"
else
    echo -e "${YELLOW}⚠${NC} No alerts currently in Alertmanager"
    echo "   Wait for TestAlert to fire, or run: $0 test-alert"
fi
echo ""

# Check Prometheus is sending alerts
echo "7. Checking Prometheus -> Alertmanager connection..."
if curl -s http://localhost:9090/api/v1/alertmanagers 2>/dev/null | grep -q "alertmanager:9093"; then
    echo -e "${GREEN}✓${NC} Prometheus is configured to send alerts to Alertmanager"
else
    echo -e "${YELLOW}⚠${NC} Could not verify Prometheus configuration"
fi
echo ""

# Summary
echo "=== Verification Summary ==="
echo ""
echo "Configuration Checklist:"
echo "  [ ] All services running"
echo "  [ ] Webhook URL configured in alertmanager.yml"
echo "  [ ] Alertmanager restarted after config change"
echo "  [ ] Mattermost webhook created"
echo ""
echo "To test the integration:"
echo "  1. Run: ./commands.sh test-alert"
echo "  2. Check Mattermost channel for the alert"
echo "  3. Or wait for TestAlert to fire (check Prometheus alerts page)"
echo ""
echo "Next steps:"
echo "  - Visit http://localhost:9090/alerts to see firing alerts"
echo "  - Visit http://localhost:9093 to see Alertmanager status"
echo "  - Check your Mattermost channel for notifications"
echo "  - Proceed to Step 6: End-to-End Testing"
