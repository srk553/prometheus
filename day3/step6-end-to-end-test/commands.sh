#!/bin/bash

# Step 6: End-to-End Testing Commands
# This script contains all commands needed for end-to-end testing

echo "=== End-to-End Testing Commands ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Show all URLs
echo -e "${BLUE}Service URLs:${NC}"
echo "  Prometheus:    http://localhost:9090"
echo "  Alertmanager:  http://localhost:9093"
echo "  Mattermost:    http://localhost:8065"
echo ""

# Test commands
echo "Available Tests:"
echo ""

echo "1. ${YELLOW}Start all services${NC}:"
echo "   $0 start"
echo ""

echo "2. ${YELLOW}Run full verification${NC}:"
echo "   $0 verify"
echo ""

echo "3. ${YELLOW}Send manual test alert${NC}:"
echo "   $0 send-alert"
echo ""

echo "4. ${YELLOW}Check Prometheus alerts${NC}:"
echo "   $0 check-prometheus"
echo ""

echo "5. ${YELLOW}Check Alertmanager${NC}:"
echo "   $0 check-alertmanager"
echo ""

echo "6. ${YELLOW}Test webhook${NC}:"
echo "   $0 test-webhook <webhook-url>"
echo ""

echo "7. ${YELLOW}Simulate CPU load${NC}:"
echo "   $0 stress-cpu [duration_seconds]"
echo ""

echo "8. ${YELLOW}View all logs${NC}:"
echo "   $0 logs"
echo ""

echo "9. ${YELLOW}Stop all services${NC}:"
echo "   $0 stop"
echo ""

echo "10. ${YELLOW}Stop and clean all data${NC}:"
echo "   $0 clean"
echo ""

# Execute commands if argument provided
case "$1" in
  start)
    echo -e "${GREEN}Starting all services...${NC}"
    cd ../step5-webhook-integration && docker compose up -d
    echo ""
    echo "Waiting for services to be ready..."
    sleep 5
    echo "✅ Services started!"
    echo ""
    echo "Next: Run '$0 verify' to check everything is working"
    ;;
    
  verify)
    echo -e "${GREEN}Running full verification...${NC}"
    cd ../step5-webhook-integration && ./verify.sh
    ;;
    
  send-alert)
    echo -e "${GREEN}Sending manual test alert...${NC}"
    echo ""
    curl -X POST http://localhost:9093/api/v1/alerts \
         -H 'Content-Type: application/json' \
         -d '[{
           "labels": {
             "alertname": "ManualE2ETest",
             "severity": "info",
             "test": "true"
           },
           "annotations": {
             "summary": "End-to-end test alert",
             "description": "This alert was triggered manually to test the complete pipeline"
           },
           "startsAt": "'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"
         }]'
    echo ""
    echo ""
    echo -e "${GREEN}✅ Test alert sent!${NC}"
    echo ""
    echo "Check these locations:"
    echo "  1. Alertmanager: http://localhost:9093"
    echo "  2. Mattermost channel"
    ;;
    
  check-prometheus)
    echo -e "${GREEN}Checking Prometheus alerts...${NC}"
    echo ""
    ALERTS=$(curl -s http://localhost:9090/api/v1/alerts | python3 -m json.tool 2>/dev/null)
    if [ -z "$ALERTS" ]; then
      echo "No alerts currently in Prometheus"
    else
      echo "$ALERTS"
    fi
    ;;
    
  check-alertmanager)
    echo -e "${GREEN}Checking Alertmanager alerts...${NC}"
    echo ""
    ALERTS=$(curl -s http://localhost:9093/api/v1/alerts | python3 -m json.tool 2>/dev/null)
    if [ -z "$ALERTS" ]; then
      echo "No alerts currently in Alertmanager"
    else
      echo "$ALERTS"
    fi
    ;;
    
  test-webhook)
    if [ -z "$2" ]; then
      echo "Usage: $0 test-webhook <webhook-url>"
      echo "Example: $0 test-webhook http://localhost:8065/hooks/abc123"
      exit 1
    fi
    echo -e "${GREEN}Testing webhook: $2${NC}"
    echo ""
    curl -X POST -H 'Content-Type: application/json' \
         -d '{"text":"🧪 End-to-end webhook test"}' \
         "$2"
    echo ""
    echo ""
    echo -e "${GREEN}✅ Webhook test sent!${NC}"
    echo "Check your Mattermost channel."
    ;;
    
  stress-cpu)
    DURATION=${2:-30}
    echo -e "${YELLOW}Simulating CPU load for $DURATION seconds...${NC}"
    echo "This may trigger the HighCPUUsage alert"
    echo ""
    
    if command -v stress &> /dev/null; then
      stress --cpu $(nproc) --timeout ${DURATION}s
    else
      echo "Installing stress tool..."
      if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y stress
      elif command -v yum &> /dev/null; then
        sudo yum install -y stress
      else
        echo "Could not install stress. Using alternative method..."
        # Alternative: Use Python to consume CPU
        python3 -c "
import multiprocessing
import time

def cpu_load():
    while True:
        pass

processes = []
for _ in range(multiprocessing.cpu_count()):
    p = multiprocessing.Process(target=cpu_load)
    p.start()
    processes.append(p)

time.sleep($DURATION)

for p in processes:
    p.terminate()
" 2>/dev/null || echo "Could not generate CPU load. Please install 'stress' package."
      fi
    fi
    
    echo ""
    echo -e "${GREEN}CPU load simulation complete${NC}"
    echo "Check Prometheus: http://localhost:9090/alerts"
    ;;
    
  logs)
    echo -e "${GREEN}Showing logs from all services...${NC}"
    echo "Press Ctrl+C to exit"
    echo ""
    cd ../step5-webhook-integration && docker compose logs -f
    ;;
    
  stop)
    echo -e "${YELLOW}Stopping all services...${NC}"
    cd ../step5-webhook-integration && docker compose down
    echo -e "${GREEN}✅ All services stopped${NC}"
    ;;
    
  clean)
    echo -e "${YELLOW}WARNING: This will stop all services and DELETE all data!${NC}"
    read -p "Are you sure? [y/N] " confirm
    if [[ $confirm == [yY] ]]; then
      cd ../step5-webhook-integration && docker compose down -v
      echo -e "${GREEN}✅ All services stopped and data removed${NC}"
    else
      echo "Cancelled."
    fi
    ;;
    
  full-test)
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}     Running Full End-to-End Test       ${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    
    # Start services
    echo "1. Starting services..."
    $0 start
    echo ""
    
    # Verify
    echo "2. Running verification..."
    $0 verify
    echo ""
    
    # Send test alert
    echo "3. Sending test alert..."
    $0 send-alert
    echo ""
    
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}     Test Complete!                     ${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "Next steps:"
    echo "  - Open http://localhost:9090/alerts (Prometheus)"
    echo "  - Open http://localhost:9093 (Alertmanager)"
    echo "  - Open http://localhost:8065 (Mattermost)"
    echo "  - Verify alert appears in all three places"
    ;;
    
  *)
    echo "Usage: $0 {start|verify|send-alert|check-prometheus|check-alertmanager|test-webhook <url>|stress-cpu [duration]|logs|stop|clean|full-test}"
    ;;
esac
