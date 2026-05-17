# Deployment Configuration Values

## Application Settings

# Application name and version
APP_NAME=myapp
APP_VERSION=1.0.0
ENVIRONMENT=production

## Image Settings

# Container registry
REGISTRY=myregistry.azurecr.io
IMAGE_NAME=myapp
IMAGE_TAG=latest
IMAGE_PULL_POLICY=Always

# Full image URL (auto-generated)
# FULL_IMAGE={{REGISTRY}}/{{IMAGE_NAME}}:{{IMAGE_TAG}}

## Namespace

NAMESPACE=myapp
CREATE_NAMESPACE=true

## Deployment Settings

# Number of replicas
REPLICAS=3
MIN_REPLICAS=2
MAX_REPLICAS=10

# Update strategy
UPDATE_STRATEGY=RollingUpdate
MAX_SURGE=1
MAX_UNAVAILABLE=0

## Resource Limits

# Requests (guaranteed resources)
REQUEST_CPU=100m
REQUEST_MEMORY=128Mi

# Limits (maximum resources)
LIMIT_CPU=500m
LIMIT_MEMORY=512Mi

## Health Checks

# Liveness probe
LIVENESS_PATH=/health/live
LIVENESS_INITIAL_DELAY=30
LIVENESS_PERIOD=10
LIVENESS_TIMEOUT=5
LIVENESS_FAILURE_THRESHOLD=3

# Readiness probe
READINESS_PATH=/health/ready
READINESS_INITIAL_DELAY=10
READINESS_PERIOD=5
READINESS_TIMEOUT=3
READINESS_FAILURE_THRESHOLD=2

## Service Settings

# Service type
SERVICE_TYPE=ClusterIP

# Service port
SERVICE_PORT=80
TARGET_PORT=8080

# LoadBalancer service (optional)
ENABLE_LOADBALANCER=true
LOADBALANCER_PORT=80

## Ingress Settings

INGRESS_ENABLED=true
INGRESS_CLASS=nginx
INGRESS_HOST=myapp.example.com
INGRESS_TAIN_ENABLED=true

# Multiple domains
INGRESS_HOSTS=["myapp.example.com", "www.myapp.example.com", "api.myapp.example.com"]

## TLS/Certificate Settings

ENABLE_TLS=true
TLS_ISSUER=letsencrypt-prod
CERTIFICATE_EMAIL=admin@example.com

## RBAC Settings

CREATE_SERVICE_ACCOUNT=true
SERVICE_ACCOUNT_NAME=myapp-sa
CREATE_ROLE=true
CREATE_ROLEBINDING=true

## Network Policy Settings

ENABLE_NETWORK_POLICY=true
DENY_ALL_INGRESS=false

## Autoscaling Settings

ENABLE_HPA=true
HPA_MIN_REPLICAS=2
HPA_MAX_REPLICAS=10
HPA_CPU_THRESHOLD=70
HPA_MEMORY_THRESHOLD=80

## Pod Disruption Budget

ENABLE_PDB=true
MIN_AVAILABLE=1

## Security Settings

ENABLE_SECURITY_CONTEXT=true
RUN_AS_NON_ROOT=true
RUN_AS_USER=1000
FS_GROUP=1000

## ConfigMap/Secret Settings

ENABLE_CONFIGMAP=true
ENABLE_SECRET=true

# Environment variables
ENV_VARS=[
  "ENVIRONMENT=production",
  "LOG_LEVEL=info",
  "DEBUG=false"
]

## Pod Affinity

ENABLE_POD_ANTI_AFFINITY=true
AFFINITY_TYPE=preferredDuringSchedulingIgnoredDuringExecution

## Monitoring/Observability

ENABLE_PROMETHEUS_METRICS=true
PROMETHEUS_PORT=8080
PROMETHEUS_PATH=/metrics

## Azure-Specific Settings

# Azure Container Registry
ACR_NAME=myregistry
ACR_SKU=Standard

# Azure resource group (if deploying separately)
AZURE_RESOURCE_GROUP=myResourceGroup
AZURE_CLUSTER_NAME=myCluster

# Application Gateway (if using Azure AGIC)
ENABLE_APPLICATION_GATEWAY=false
AGW_BACKEND_POOL_ID=/subscriptions/{}/resourceGroups/{}/providers/Microsoft.Network/applicationGateways/{}/backendAddressPools/{}

## Logging Settings

LOG_LEVEL=INFO
LOG_FORMAT=json

## Backup/DR Settings

ENABLE_BACKUP=false
BACKUP_RETENTION_DAYS=7

## Monitoring & Alerts

ENABLE_MONITORING=true
ENABLE_ALERTS=true
ALERT_EMAIL=ops@example.com

## Labels & Annotations

LABELS=[
  "app=myapp",
  "version=v1",
  "environment=production"
]

ANNOTATIONS=[
  "prometheus.io/scrape=true",
  "prometheus.io/port=8080"
]

## Port Configuration

# Application port
APP_PORT=8080

# Exposed service ports
EXPOSED_PORTS=[
  {
    "name": "http",
    "port": 80,
    "targetPort": 8080,
    "protocol": "TCP"
  },
  {
    "name": "https",
    "port": 443,
    "targetPort": 8443,
    "protocol": "TCP"
  }
]

## Database Settings (if applicable)

DATABASE_ENABLED=false
DATABASE_HOST=database.myapp.svc.cluster.local
DATABASE_PORT=5432
DATABASE_NAME=myapp
DATABASE_USER=appuser

## Cache Settings (if applicable)

REDIS_ENABLED=false
REDIS_HOST=redis.myapp.svc.cluster.local
REDIS_PORT=6379

## Storage Settings

STORAGE_ENABLED=false
STORAGE_CLASS=standard
STORAGE_SIZE=10Gi
STORAGE_MOUNT_PATH=/data

---

# Usage Instructions

1. Copy this file to a `.env` or `config.yaml`
2. Update the values based on your requirements
3. Use these values to customize the manifests

## Example: Using with Kustomize

Create `kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

namespace: myapp

commonLabels:
  app: myapp
  environment: production

images:
  - name: myapp
    newName: myregistry.azurecr.io/myapp
    newTag: latest

replicas:
  - name: myapp-deployment
    count: 3
```

## Example: Using with Helm

Create a values file for Helm:

```yaml
namespace:
  name: myapp

image:
  registry: myregistry.azurecr.io
  name: myapp
  tag: latest
  pullPolicy: Always

deployment:
  replicas: 3
  
service:
  type: ClusterIP
  port: 80
  targetPort: 8080

ingress:
  enabled: true
  hosts:
    - myapp.example.com

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 500m
    memory: 512Mi
```
