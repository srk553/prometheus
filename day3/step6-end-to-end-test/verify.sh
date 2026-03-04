#!/bin/bash

# Verification script for Step 6: End-to-End Testing

echo "=== End-to-End Testing Verification ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Track overall status
ALL_PASS=true

# Header
echo -e "${BLUE}Testing Complete Alert Pipeline${NC}"
echo "=================================="
echo ""

# Test 1: Check all services are running
echo -e "${BLUE}Test 1: Service Status${NC}"
CONTAINERS=("prometheus" "alertmanager" "mattermost" "mattermost-db")
for container in "${CONTAINERS[@]}"; do
    if docker ps | grep -q "$container"; then
        echo -e "  ${GREEN}✓${NC} $container"
    else
        echo -e "  ${RED}✗${NC} $container (NOT RUNNING)"
        ALL_PASS=false
    fi
done
echo ""

# Test 2: Check Prometheus health
echo -e "${BLUE}Test 2: Prometheus Health${NC}"
if curl -s http://localhost:9090/-/healthy > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Prometheus is healthy"
else
    echo -e "  ${RED}✗${NC} Prometheus is not responding"
    ALL_PASS=false
fi
echo ""

# Test 3: Check Alertmanager health
echo -e "${BLUE}Test 3: Alertmanager Health${NC}"
if curl -s http://localhost:9093/-/healthy > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Alertmanager is healthy"
else
    echo -e "  ${RED}✗${NC} Alertmanager is not responding"
    ALL_PASS=false
fi
echo ""

# Test 4: Check Mattermost health
echo -e "${BLUE}Test 4: Mattermost Health${NC}"
if curl -s http://localhost:8065/api/v4/system/ping 2>/dev/null | grep -q '"status":"OK"'; then
    echo -e "  ${GREEN}✓${NC} Mattermost is ready"
else
    echo -e "  ${YELLOW}⚠${NC} Mattermost may still be initializing"
fi
echo ""

# Test 5: Check Prometheus -> Alertmanager connection
echo -e "${BLUE}Test 5: Prometheus → Alertmanager Connection${NC}"
if docker exec prometheus wget -qO- http://alertmanager:9093/-/healthy > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Prometheus can reach Alertmanager"
else
    echo -e "  ${RED}✗${NC} Prometheus cannot reach Alertmanager"
    ALL_PASS=false
fi
echo ""

# Test 6: Check webhook configuration
echo -e "${BLUE}Test 6: Webhook Configuration${NC}"
if [ -f ../step5-webhook-integration/alertmanager/alertmanager.yml ]; then
    if grep -q "YOUR_WEBHOOK_ID" ../step5-webhook-integration/alertmanager/alertmanager.yml; then
        echo -e "  ${RED}✗${NC} Webhook URL not configured (YOUR_WEBHOOK_ID found)"
        ALL_PASS=false
    else
        echo -e "  ${GREEN}✓${NC} Webhook URL is configured"
    fi
else
    echo -e "  ${YELLOW}⚠${NC} Cannot check webhook configuration"
fi
echo ""

# Test 7: Check alert rules are loaded
echo -e "${BLUE}Test 7: Alert Rules Loaded${NC}"
RULE_COUNT=$(curl -s http://localhost:9090/api/v1/rules 2>/dev/null | grep -o '"name"' | wc -l)
if [ "$RULE_COUNT" -gt 0 ]; then
    echo -e "  ${GREEN}✓${NC} $RULE_COUNT alert rule groups loaded"
else
    echo -e "  ${RED}✗${NC} No alert rules loaded"
    ALL_PASS=false
fi
echo ""

# Test 8: Check for active alerts
echo -e "${BLUE}Test 8: Active Alerts${NC}"
PROM_ALERTS=$(curl -s http://localhost:9090/api/v1/alerts 2>/dev/null | grep -o '"state":"firing"' | wc -l)
AM_ALERTS=$(curl -s http://localhost:9093/api/v1/alerts 2>/dev/null | grep -o '"labels"' | wc -l)

echo -e "  Prometheus firing alerts: $PROM_ALERTS"
echo -e "  Alertmanager alerts: $AM_ALERTS"

if [ "$PROM_ALERTS" -eq 0 ]; then
    echo -e "  ${YELLOW}⚠${NC} No firing alerts in Prometheus (TestAlert should fire automatically)"
else
    echo -e "  ${GREEN}✓${NC} Alerts are firing"
fi
echo ""

# Test 9: Network connectivity
echo -e "${BLUE}Test 9: Network Connectivity${NC}"
if docker exec alertmanager wget -qO- http://mattermost:8065/api/v4/system/ping > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} Alertmanager can reach Mattermost"
else
    echo -e "  ${YELLOW}⚠${NC} Could not verify Alertmanager → Mattermost connectivity"
fi
echo ""

# Summary
echo "=================================="
echo -e "${BLUE}Test Summary${NC}"
echo "=================================="
echo ""

if [ "$ALL_PASS" = true ]; then
    echo -e "${GREEN}✓ All critical tests passed!${NC}"
    echo ""
    echo "The alert pipeline is ready for testing."
    echo ""
    echo "Next: Run ./commands.sh send-alert to test the complete flow"
else
    echo -e "${YELLOW}⚠ Some tests failed.${NC}"
    echo ""
    echo "Please fix the issues above before testing."
    echo "Common fixes:"
    echo "  - Run: ./commands.sh start"
    echo "  - Update webhook URL in alertmanager.yml"
    echo "  - Restart services: docker compose restart"
fi

echo ""
echo "=================================="
echo "Quick Links:"
echo "  Prometheus:   http://localhost:9090"
echo "  Alertmanager: http://localhost:9093"
echo "  Mattermost:   http://localhost:8065"
echo "=================================="
