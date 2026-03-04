#!/bin/bash

# Verification script for Step 1: Prometheus Setup

echo "=== Verifying Prometheus Setup ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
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

# Check if Prometheus is responding
echo "2. Checking Prometheus health..."
if curl -s http://localhost:9090/-/healthy > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Prometheus is healthy"
else
    echo -e "${RED}✗${NC} Prometheus is not responding"
    echo "   Check logs: docker compose logs prometheus"
    exit 1
fi
echo ""

# Check if Prometheus is ready
echo "3. Checking Prometheus readiness..."
if curl -s http://localhost:9090/-/ready > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Prometheus is ready"
else
    echo -e "${RED}✗${NC} Prometheus is not ready yet"
    echo "   Wait a few seconds and try again"
    exit 1
fi
echo ""

# Check if prometheus.yml is loaded
echo "4. Checking configuration..."
if curl -s http://localhost:9090/api/v1/status/config | grep -q "prometheus.yml"; then
    echo -e "${GREEN}✓${NC} Configuration loaded successfully"
else
    echo -e "${RED}✗${NC} Configuration not loaded properly"
    exit 1
fi
echo ""

# Check targets
echo "5. Checking scrape targets..."
TARGETS=$(curl -s http://localhost:9090/api/v1/targets | grep -o '"health":"up"' | wc -l)
if [ "$TARGETS" -gt 0 ]; then
    echo -e "${GREEN}✓${NC} Found $TARGETS healthy target(s)"
else
    echo -e "${RED}✗${NC} No healthy targets found"
    echo "   Check: http://localhost:9090/targets"
fi
echo ""

echo "=== Verification Complete ==="
echo ""
echo "Prometheus is running at: http://localhost:9090"
echo ""
echo "Next steps:"
echo "  - Visit http://localhost:9090 to access the UI"
echo "  - Go to Status > Targets to see configured targets"
echo "  - Try a query: go_goroutines()"
echo "  - Proceed to Step 2: Alert Rules"
