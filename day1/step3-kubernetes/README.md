# Step 3: Prometheus with Kubernetes (Minikube)

## Overview

In this step, you'll deploy Prometheus to a Kubernetes cluster using Minikube. This demonstrates how Prometheus would be deployed in a production Kubernetes environment.

## Learning Objectives

- Install Minikube and kubectl (if not already installed)
- Start a local Kubernetes cluster
- Deploy Prometheus using Kubernetes manifests
- Understand Kubernetes resources: ConfigMap, Deployment, Service, RBAC
- Access Prometheus running in Kubernetes

## Prerequisites

Before starting, ensure:

- kubectl is installed
- Minikube is installed
- A hypervisor (KVM2, VirtualBox, or HyperKit) is available
- At least 8GB RAM available

Check your setup:

```bash
kubectl version --client
minikube version
```

## Installing Minikube and kubectl

If you haven't installed these yet:

### Install kubectl

```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
kubectl version --client
```

### Install Minikube

```bash
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
rm minikube-linux-amd64
minikube version
```

### Install a Hypervisor

For Linux, KVM2 is recommended:

```bash
# Install libvirt and KVM
sudo apt-get update
sudo apt-get install -y libvirt-bin qemu-kvm

# Download and install kvm2 driver
curl -LO https://storage.googleapis.com/minikube/releases/latest/docker-machine-driver-kvm2
sudo install docker-machine-driver-kvm2 /usr/local/bin/
```

Alternatively, install VirtualBox from https://www.virtualbox.org/wiki/Linux_Downloads

## Starting Minikube

### Create the Minikube Cluster

Start Minikube with the KVM2 driver (recommended for Linux):

```bash
minikube start --driver=kvm2 --memory=4096 --cpus=4
```

Or with VirtualBox:

```bash
minikube start --driver=virtualbox --memory=4096 --cpus=4
```

Or let Minikube choose the best available driver:

```bash
minikube start --memory=4096 --cpus=4
```

This may take a few minutes on first start as it downloads the ISO.

### Verify Minikube is Running

```bash
# Check cluster status
minikube status

# Get nodes
kubectl get nodes

# Get pods
kubectl get pods -A
```

You should see the minikube node is "Ready".

### Enable Kubernetes Dashboard (Optional)

```bash
minikube dashboard
```

This opens the Kubernetes dashboard in your browser.

## Deploying Prometheus to Kubernetes

Now we'll deploy Prometheus using Kubernetes manifests. All files are in the `manifests/` folder.

### Understanding the Manifests

We'll create these Kubernetes resources:

1. **ServiceAccount** - Identity for Prometheus to access Kubernetes API
2. **ClusterRole** - Permissions for Prometheus to read cluster resources
3. **ClusterRoleBinding** - Binds the ServiceAccount to the ClusterRole
4. **ConfigMap** - Prometheus configuration file
5. **Deployment** - Pod specification for Prometheus
6. **Service** - Network access to Prometheus

### Create the Manifests

Create the following files in the `manifests/` directory:

#### 1. RBAC (prometheus-rbac.yaml)

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: prometheus
  namespace: default
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prometheus
rules:
  - apiGroups: [""]
    resources:
      - nodes
      - nodes/proxy
      - services
      - endpoints
      - pods
    verbs:
      - get
      - list
      - watch
  - apiGroups:
      - networking.k8s.io
    resources:
      - ingresses
    verbs:
      - get
      - list
      - watch
  - nonResourceURLs:
      - /metrics
    verbs:
      - get
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: prometheus
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: prometheus
subjects:
  - kind: ServiceAccount
    name: prometheus
    namespace: default
```

Apply this manifest:

```bash
kubectl apply -f manifests/prometheus-rbac.yaml
```

#### 2. ConfigMap (prometheus-configmap.yaml)

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-config
  namespace: default
data:
  prometheus.yml: |
    global:
      scrape_interval: 15s
      evaluation_interval: 15s

    scrape_configs:
      - job_name: 'kubernetes-apiservers'
        kubernetes_sd_configs:
          - role: endpoints
        scheme: https
        tls_config:
          ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
        bearer_token_file: /var/run/secrets/kubernetes.io/serviceaccount/token
        relabel_configs:
          - source_labels: [__meta_kubernetes_namespace, __meta_kubernetes_service_name, __meta_kubernetes_endpoint_port_name]
            action: keep
            regex: default;kubernetes;https

      - job_name: 'kubernetes-nodes'
        kubernetes_sd_configs:
          - role: node
        scheme: https
        tls_config:
          ca_file: /var/run/secrets/kubernetes.io/serviceaccount/ca.crt
        bearer_token_file: /var/run/secrets/kubernetes.io/serviceaccount/token
        relabel_configs:
          - action: labelmap
            regex: __meta_kubernetes_node_label_(.+)

      - job_name: 'kubernetes-pods'
        kubernetes_sd_configs:
          - role: pod
        relabel_configs:
          - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
            action: keep
            regex: true
          - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path]
            action: replace
            target_label: __metrics_path__
            regex: (.+)
          - source_labels: [__address__, __meta_kubernetes_pod_annotation_prometheus_io_port]
            action: replace
            regex: ([^:]+)(?::\d+)?;(\d+)
            replacement: $1:$2
            target_label: __address__
          - action: labelmap
            regex: __meta_kubernetes_pod_label_(.+)
          - source_labels: [__meta_kubernetes_namespace]
            action: replace
            target_label: kubernetes_namespace
          - source_labels: [__meta_kubernetes_pod_name]
            action: replace
            target_label: kubernetes_pod_name

      - job_name: 'prometheus'
        static_configs:
          - targets: ['localhost:9090']
```

Apply this manifest:

```bash
kubectl apply -f manifests/prometheus-configmap.yaml
```

#### 3. Deployment (prometheus-deployment.yaml)

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: prometheus
  namespace: default
  labels:
    app: prometheus
spec:
  replicas: 1
  selector:
    matchLabels:
      app: prometheus
  template:
    metadata:
      labels:
        app: prometheus
    spec:
      serviceAccountName: prometheus
      containers:
        - name: prometheus
          image: prom/prometheus:latest
          args:
            - "--config.file=/etc/prometheus/prometheus.yml"
            - "--storage.tsdb.path=/prometheus"
            - "--web.console.libraries=/usr/share/prometheus/console_libraries"
            - "--web.console.templates=/usr/share/prometheus/consoles"
            - "--web.enable-lifecycle"
          ports:
            - containerPort: 9090
              name: http
          volumeMounts:
            - name: config
              mountPath: /etc/prometheus
            - name: data
              mountPath: /prometheus
          resources:
            requests:
              cpu: 100m
              memory: 200Mi
            limits:
              cpu: 500m
              memory: 1Gi
      volumes:
        - name: config
          configMap:
            name: prometheus-config
        - name: data
          emptyDir: {}
```

Apply this manifest:

```bash
kubectl apply -f manifests/prometheus-deployment.yaml
```

#### 4. Service (prometheus-service.yaml)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: prometheus
  namespace: default
  labels:
    app: prometheus
spec:
  type: NodePort
  ports:
    - port: 9090
      targetPort: 9090
      nodePort: 30090
      protocol: TCP
      name: http
  selector:
    app: prometheus
```

Apply this manifest:

```bash
kubectl apply -f manifests/prometheus-service.yaml
```

## Verifying the Deployment

### Check Resources

```bash
# Check ServiceAccount
kubectl get serviceaccount prometheus

# Check ClusterRole
kubectl get clusterrole prometheus

# Check ClusterRoleBinding
kubectl get clusterrolebinding prometheus

# Check ConfigMap
kubectl get configmap prometheus-config

# Check Deployment
kubectl get deployment prometheus

# Check Service
kubectl get service prometheus
```

### Check Pod Status

```bash
kubectl get pods -l app=prometheus
```

Wait for the pod to be "Running":

```
NAME                        READY   STATUS    RESTARTS   AGE
prometheus-xxxxxxxx-xx      1/1     Running   0          1m
```

### Check Pod Logs

```bash
kubectl logs -l app=prometheus
```

### Describe the Deployment

```bash
kubectl describe deployment prometheus
```

### Describe the Service

```bash
kubectl describe service prometheus
```

## Accessing Prometheus

### Method 1: Using Minikube Service

Get the Minikube node IP and access Prometheus:

```bash
# Get the Minikube IP
minikube ip

# Access Prometheus
minikube service prometheus --url
```

Open the URL shown (typically `http://<minikube-ip>:30090`)

### Method 2: Using Port Forwarding

```bash
kubectl port-forward service/prometheus 9090:9090
```

Then access Prometheus at `http://localhost:9090`

### Method 3: Using NodePort Directly

```bash
# Get Minikube IP
minikube ip

# Access Prometheus at http://<minikube-ip>:30090
```

## Exploring the Kubernetes Prometheus UI

Once connected, try these queries specific to Kubernetes:

```promql
# Kubernetes API server status
up{job="kubernetes-apiservers"}

# Kubernetes nodes
up{job="kubernetes-nodes"}

# Pods being scraped
up{job="kubernetes-pods"}

# Prometheus itself
up{job="prometheus"}

# Container CPU usage (if metrics available)
rate(container_cpu_usage_seconds_total[5m])
```

Check the Status > Targets page to see all discovered Kubernetes targets.

## Managing Prometheus in Kubernetes

### View Prometheus Pod

```bash
kubectl get pods -l app=prometheus
```

### Access Prometheus Shell

```bash
kubectl exec -it <pod-name> -- sh
```

### Reload Configuration

```bash
kubectl rollout restart deployment prometheus
```

Or apply the configmap again:

```bash
kubectl apply -f manifests/prometheus-configmap.yaml
```

### Scale Prometheus (if needed)

```bash
kubectl scale deployment prometheus --replicas=2
```

### View Logs

```bash
kubectl logs -f deployment/prometheus
```

## Cleanup

To remove all Prometheus resources:

```bash
kubectl delete -f manifests/prometheus-service.yaml
kubectl delete -f manifests/prometheus-deployment.yaml
kubectl delete -f manifests/prometheus-configmap.yaml
kubectl delete -f manifests/prometheus-rbac.yaml
```

To stop Minikube:

```bash
minikube stop
```

To delete the Minikube cluster:

```bash
minikube delete
```

## Troubleshooting

### Pod not starting

```bash
kubectl describe pod -l app=prometheus
```

Check events at the bottom of the output.

### Can't access Prometheus

Check the service:

```bash
kubectl get svc prometheus
```

Check endpoints:

```bash
kubectl get endpoints prometheus
```

Ensure the pod is running and has endpoints.

### ConfigMap not updating

The Deployment needs to be restarted to pick up ConfigMap changes:

```bash
kubectl rollout restart deployment prometheus
```

### Minikube won't start

Check virtualization support:

```bash
grep -E 'vmx|svm' /proc/cpuinfo
```

If using KVM, ensure libvirtd is running:

```bash
sudo systemctl status libvirtd
```

## What's Next?

Congratulations! You've completed Day 1 labs!

You now know how to:
- Run Prometheus in Docker containers
- Deploy Prometheus to Kubernetes

Continue with Day 2 to learn about:
- Prometheus configuration
- Service discovery
- Relabeling configs

## References

- Kubernetes Documentation: https://kubernetes.io/docs/
- Prometheus Kubernetes Adapter: https://github.com/prometheus/prometheus/tree/main/discovery/kubernetes
- Minikube Documentation: https://minikube.sigs.k8s.io/docs/
