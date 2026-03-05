# Step 7: SNMP Exporter

## Overview

SNMP Exporter allows monitoring of network devices via SNMP (Simple Network Management Protocol). It can query routers, switches, servers, and other SNMP-enabled devices.

## Learning Objectives

- Query interface metrics
- Query network device metrics
- Understand SNMP OIDs
- Monitor network interfaces

## Prerequisites

Make sure services are running:

```bash
cd day2-5
docker compose up -d
```

Wait 30 seconds, then access:

- **Prometheus**: http://localhost:9090
- **SNMP Exporter**: http://localhost:9116

---

## SNMP Exporter Overview

SNMP (Simple Network Management Protocol) is used to monitor network devices:

- Routers
- Switches
- Firewalls
- Servers with SNMP
- Printers
- UPS systems

---

## Interface Metrics

### if_mib (Interface MIB)

The most common SNMP module for network interfaces.

### ifNumber

Number of network interfaces.

```promql
# Number of interfaces
ifNumber
```

---

### ifDescr

Interface description.

```promql
# Interface descriptions
ifDescr
```

---

### ifType

Interface type (ethernet, loopback, etc.).

```promql
# Interface types
ifType
```

---

### ifSpeed

Interface speed in bits per second.

```promql
# Interface speeds
ifSpeed
```

---

### ifPhysAddress

MAC address.

```promql
# MAC addresses
ifPhysAddress
```

---

### ifAdminStatus

Administrative status (up/down/testing).

```promql
# Admin status (1=up, 2=down, 3=testing)
ifAdminStatus
```

---

### ifOperStatus

Operational status.

```promql
# Oper status (1=up, 2=down, 3=testing, 4=unknown)
ifOperStatus
```

---

### ifInOctets

Bytes received (counter).

```promql
# In octets
ifInOctets

# In rate
rate(ifInOctets[5m])
```

---

### ifOutOctets

Bytes transmitted (counter).

```promql
# Out octets
ifOutOctets

# Out rate
rate(ifOutOctets[5m])
```

---

### ifInUcastPkts

Unicast packets received.

```promql
# In unicast packets
ifInUcastPkts

# In packet rate
rate(ifInUcastPkts[5m])
```

---

### ifOutUcastPkts

Unicast packets transmitted.

```promql
# Out unicast packets
ifOutUcastPkts
```

---

### ifInErrors

Receive errors.

```promql
# In errors
ifInErrors
```

---

### ifOutErrors

Transmit errors.

```promql
# Out errors
ifOutErrors
```

---

## Utilization Calculations

### Interface Utilization Percentage

```promql
# Input utilization %
rate(ifInOctets[5m]) / ifSpeed * 100

# Output utilization %
rate(ifOutOctets[5m]) / ifSpeed * 100
```

---

### Combined Utilization

```promql
# Total utilization (both directions)
(rate(ifInOctets[5m]) + rate(ifOutOctets[5m])) / ifSpeed * 100
```

---

## Up/Down Status

### Interface Status

```promql
# Interfaces that are up
ifOperStatus == 1
```

---

### Interfaces That Are Down

```promql
# Interfaces that are down
ifOperStatus != 1
```

---

### Admin vs Oper Status

Compare administrative vs operational:

```promql
# Mismatch (admin up but oper down)
ifAdminStatus == 1 and ifOperStatus != 1
```

---

## Error Rates

### Error Rate

```promql
# Input error rate
rate(ifInErrors[5m])

# Output error rate
rate(ifOutErrors[5m])
```

---

### Error Percentage

```promql
# Input error %
rate(ifInErrors[5m]) / rate(ifInOctets[5m]) * 100
```

---

## Common Queries

### All Interface Speeds

```promql
ifSpeed
```

---

### Interfaces Up

```promql
# Count interfaces that are up
count(ifOperStatus == 1)
```

---

### Network In Rate

```promql
# Total input
sum(rate(ifInOctets[5m]))
```

---

### Network Out Rate

```promql
# Total output
sum(rate(ifOutOctets[5m]))
```

---

### Interface Utilization

```promql
# Utilization for each interface
(rate(ifInOctets[5m]) + rate(ifOutOctets[5m])) / ifSpeed * 100
```

---

## Testing SNMP

The SNMP Exporter is configured but may not have targets to query. To test:

1. You need a real SNMP device
2. Or use a SNMP simulator
3. Or query localhost if SNMP is running locally

```bash
# Check SNMP exporter metrics
curl http://localhost:9116/snmp?target=127.0.0.1
```

---

## SNMP Versions

| Version | Security | Use Case |
|---------|----------|----------|
| SNMPv1 | Community string | Basic, read-only |
| SNMPv2c | Community string | Faster, bulk operations |
| SNMPv3 | User-based | Authentication, encryption |

---

## Common OIDs

| OID | Name | Description |
|-----|------|-------------|
| .1.3.6.1.2.1.1.1.0 | sysDescr | System description |
| .1.3.6.1.2.1.1.3.0 | sysUpTime | System uptime |
| .1.3.6.1.2.1.2.1.0 | ifNumber | Number of interfaces |
| .1.3.6.1.2.1.2.2.1.2 | ifDescr | Interface description |
| .1.3.6.1.2.1.2.2.1.10 | ifInOctets | In bytes |
| .1.3.6.1.2.1.2.2.1.16 | ifOutOctets | Out bytes |
| .1.3.6.1.2.1.2.2.1.5 | ifSpeed | Interface speed |
| .1.3.6.1.2.1.2.2.1.8 | ifOperStatus | Operational status |

---

## Practice Exercises

### Exercise 1: Interface Count

Query number of interfaces:

```promql
ifNumber
```

### Exercise 2: Interface Status

Query operational status:

```promql
ifOperStatus
```

### Exercise 3: Traffic Rate

Query input rate:

```promql
rate(ifInOctets[5m])
```

### Exercise 4: Utilization

Query utilization:

```promql
rate(ifInOctets[5m]) / ifSpeed * 100
```

### Exercise 5: Errors

Query error rate:

```promql
rate(ifInErrors[5m])
```

---

## Metrics Reference

| Metric | Type | Description |
|--------|------|-------------|
| `ifNumber` | Gauge | Number of interfaces |
| `ifDescr` | Gauge | Interface description |
| `ifType` | Gauge | Interface type |
| `ifSpeed` | Gauge | Interface speed (bps) |
| `ifPhysAddress` | Gauge | MAC address |
| `ifAdminStatus` | Gauge | Admin status |
| `ifOperStatus` | Gauge | Operational status |
| `ifInOctets` | Counter | In bytes |
| `ifOutOctets` | Counter | Out bytes |
| `ifInUcastPkts` | Counter | In unicast packets |
| `ifOutUcastPkts` | Counter | Out unicast packets |
| `ifInErrors` | Counter | In errors |
| `ifOutErrors` | Counter | Out errors |

---

## What's Next?

Congratulations! You've completed Day 2.5 - Exporter-Specific PromQL Queries.

Next steps:
- Day 3: Alerting & Notifications
- Day 4: Recording Rules
- Day 5: Grafana Integration

---

## References

- SNMP Exporter: https://github.com/prometheus/snmp_exporter
- SNMP Documentation: https://prometheus.io/docs/guides/snmp/
- SNMP MIBs: https://www.iana.org/assignments/ianaiftype-mib/ianaiftype-mib
