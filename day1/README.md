# Day 1 Labs: Prometheus Installation

## Overview

Welcome to Day 1 of the Prometheus course! These labs will guide you through installing and running Prometheus on Linux, first using Docker containers, then deploying to Kubernetes with Minikube.

## What You'll Learn

- Understand Prometheus architecture and core concepts
- Install and run Prometheus using Docker
- Deploy Prometheus to a Kubernetes cluster using Minikube
- Access the Prometheus web UI and explore basic features

## Prerequisites

Before starting, ensure you have:

- A Linux system (Ubuntu 20.04+ or similar)
- Administrative/sudo access
- Basic understanding of command line
- Minimum 4GB RAM available for Minikube

## Lab Structure

This lab is divided into three steps:

### Step 1: Binary Installation
- Download Prometheus binary
- Install as system service
- Configure and run Prometheus
- Access the Prometheus web UI

**Estimated time: 20 minutes**

### Step 2: Docker Installation
- Install Docker (if not already installed)
- Run Prometheus as a Docker container
- Access the Prometheus web UI

**Estimated time: 20 minutes**

### Step 3: Kubernetes Installation
- Install Minikube and kubectl
- Start a local Kubernetes cluster
- Deploy Prometheus using Kubernetes manifests

**Estimated time: 30 minutes**

## Quick Start

### Option 1: Complete All Steps (Recommended)

```bash
# Step 1: Binary installation
cd step1-prometheus-binary
cat README.md
# Follow the instructions in the README

# Step 2: Docker setup
cd ../step2-docker
cat README.md
# Follow the instructions to run Prometheus with Docker

# Step 3: Kubernetes setup
cd ../step3-kubernetes
cat README.md
# Follow the instructions to deploy to Minikube
```

### Option 2: Skip to Specific Method

If you're already familiar with earlier steps:

```bash
# Go directly to Docker
cd step2-docker

# Or go directly to Kubernetes
cd step3-kubernetes
```

## Service URLs

Once services are running:

| Method | URL | Port |
|--------|-----|------|
| Binary Prometheus | http://localhost:9090 | 9090 |
| Docker Prometheus | http://localhost:9090 | 9090 |
| Kubernetes Prometheus | http://localhost:30090 | 30090 |

## Architecture Overview

```
Step 1: Binary Installation
└── Prometheus (system service)
    └── localhost:9090

Step 2: Docker
└── Prometheus (container)
    └── localhost:9090

Step 3: Kubernetes (Minikube)
└── Prometheus (Pod)
    └── NodePort Service:30090
```

## Cleanup

Each step includes cleanup instructions. When moving between steps or finishing:

```bash
# Stop binary Prometheus
sudo systemctl stop prometheus

# Stop Docker containers
docker compose down

# Stop Minikube (when done with Step 3)
minikube stop
```

## What's Next?

After completing Day 1:

- Day 2: Prometheus Configuration & Scraping
- Day 3: Alerting & Notifications
- Day 4: PromQL Deep Dive
- Day 5: Grafana Integration

## Support

- Prometheus Docs: https://prometheus.io/docs/
- Docker Docs: https://docs.docker.com/
- Kubernetes Docs: https://kubernetes.io/docs/
- Minikube Docs: https://minikube.sigs.k8s.io/docs/

## License

These labs are part of the Prometheus & Grafana course.
