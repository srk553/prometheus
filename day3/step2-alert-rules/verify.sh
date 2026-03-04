#!/bin/bash

# Verification script for Step 2: Alert Rules

echo "=== Verifying Alert Rules Setup ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Prometheus container is running
echo "1. Checking if Prometheus container is running..."
if docker ps | grep -q "prometheus"; then
    echo -e "${GREEN}✓${NC} Prometheus container is running"
else
    echo -e "${RED}✗${NC} Prometheus container is NOT running"
    echo "   Run: docker compose up -d"
    exit 1
fi
echo ""

# Check if rules file is loaded
echo "2. Checking if alert rules are loaded..."
RULES_LOADED=$(curl -s http://localhost:9090/api/v1/rules | grep -o '"name"' | wc -l)
if [ "$RULES_LOADED" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Alert rules are loaded ($RULES_LOADED rule groups found)"
else
    echo -e "${RED}✗${NC} No alert rules loaded"
    echo "   Check configuration and reload: curl -X POST http://localhost:9090/-/reload"
    exit 1
fi
echo ""

# Check specific alert groups
echo "3. Checking alert groups..."
for group in "demo-alerts" "resource-alerts" "application-alerts"; do
    if curl -s http://localhost:9090/api/v1/rules | grep -q "$group"; then
        echo -e "${GREEN}✓${NC} Group '$group' loaded"
    else
        echo -e "${RED}✗${NC} Group '$group' NOT found"
    fi
done
echo ""

# Check if TestAlert is defined
echo "4. Checking TestAlert definition..."
if curl -s http://localhost:9090/api/v1/rules | grep -q "TestAlert"; then
    echo -e "${GREEN}✓${NC} TestAlert is defined"
else
    echo -e "${RED}✗${NC} TestAlert not found"
fi
echo ""

# Check alert status (pending or firing)
echo "5. Checking alert status..."
ALERTS=$(curl -s http://localhost:9090/api/v1/alerts | grep -o '"state":"firing"' | wc -l)
if [ "$ALERTS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Found $ALERTS firing alert(s)"
else
    echo -e "${YELLOW}⚠${NC} No firing alerts yet (TestAlert should fire in ~10 seconds)"
fi
echo ""

# Validate rule syntax
echo "6. Validating rule syntax..."
VALIDATION=$(docker exec prometheus promtool check rules /etc/prometheus/alert-rules.yml 2>&1)
if echo "$VALIDATION" | grep -q "SUCCESS"; then
    echo -e "${GREEN}✓${NC} Rule syntax is valid"
else
    echo -e "${RED}✗${NC} Rule syntax validation failed"
    echo "$VALIDATION"
fi
echo ""

echo "=== Verification Complete ==="
echo ""
echo "Prometheus Rules URL: http://localhost:9090/rules"
echo "Prometheus Alerts URL: http://localhost:9090/alerts"
echo ""
echo "Next steps:"
echo "  - Visit http://localhost:9090/rules to see all loaded rules"
echo "  - Visit http://localhost:9090/alerts to see alert states"
echo "  - Look for 'TestAlert' to start firing (state: pending → firing)"
echo "  - Proceed to Step 3: Alertmanager"
