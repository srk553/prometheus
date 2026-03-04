#!/bin/bash

# Verification script for Step 4: Mattermost Setup

echo "=== Verifying Mattermost Setup ==="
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

# Check Mattermost health
echo "2. Checking Mattermost health..."
HEALTH=$(curl -s http://localhost:8065/api/v4/system/ping 2>/dev/null)
if echo "$HEALTH" | grep -q '"status":"OK"' || echo "$HEALTH" | grep -q '"status":"unhealthy"'; then
    if echo "$HEALTH" | grep -q '"status":"OK"'; then
        echo -e "${GREEN}✓${NC} Mattermost is healthy"
    else
        echo -e "${YELLOW}⚠${NC} Mattermost is responding but not fully ready"
        echo "   Wait 1-2 minutes for initialization to complete"
    fi
else
    echo -e "${RED}✗${NC} Mattermost is not responding"
    echo "   Check logs: docker compose logs mattermost"
    exit 1
fi
echo ""

# Check if port 8065 is accessible
echo "3. Checking Mattermost port (8065)..."
if curl -s http://localhost:8065 > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Port 8065 is accessible"
else
    echo -e "${RED}✗${NC} Cannot connect to port 8065"
fi
echo ""

# Check if web UI is accessible
echo "4. Checking Mattermost web interface..."
if curl -s http://localhost:8065 | grep -q "mattermost" || curl -s http://localhost:8065 | grep -q "Mattermost"; then
    echo -e "${GREEN}✓${NC} Mattermost web interface is accessible"
else
    echo -e "${YELLOW}⚠${NC} Web interface check inconclusive (may still be loading)"
fi
echo ""

# Check database connection
echo "5. Checking database container..."
if docker ps | grep -q "mattermost-db"; then
    echo -e "${GREEN}✓${NC} PostgreSQL database is running"
    # Check if database is ready
    if docker logs mattermost-db 2>&1 | grep -q "database system is ready"; then
        echo -e "${GREEN}✓${NC} Database is ready to accept connections"
    else
        echo -e "${YELLOW}⚠${NC} Database may still be initializing"
    fi
else
    echo -e "${RED}✗${NC} PostgreSQL database is not running"
fi
echo ""

# Check network connectivity between containers
echo "6. Checking inter-container connectivity..."
if docker exec mattermost wget -qO- http://postgres:5432 > /dev/null 2>&1 || docker exec mattermost nc -z postgres 5432 2>/dev/null; then
    echo -e "${GREEN}✓${NC} Mattermost can reach PostgreSQL"
else
    echo -e "${YELLOW}⚠${NC} Could not verify Mattermost-PostgreSQL connection"
fi
echo ""

echo "=== Verification Complete ==="
echo ""
echo "Mattermost URL: http://localhost:8065"
echo ""
echo "Next steps:"
echo "  1. Open http://localhost:8065 in your browser"
echo "  2. Create an admin account"
echo "  3. Create a team and channel (e.g., #alerts)"
echo "  4. Create an incoming webhook:"
echo "     - Menu (≡) → Integrations → Incoming Webhooks"
echo "  5. Copy the webhook URL"
echo "  6. Proceed to Step 5: Webhook Integration"
