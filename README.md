# Kubernetes Manifests for AKS Deployment

This directory contains comprehensive Kubernetes manifests for deploying an application to an Azure Kubernetes Service (AKS) cluster.

## Files Overview

| File | Purpose |
|------|---------|
| `01-namespace.yaml` | Namespace isolation for the application |
| `02-serviceaccount.yaml` | Service account for RBAC |
| `03-rbac.yaml` | Role and RoleBinding for permissions |
| `04-deployment.yaml` | Application deployment configuration |
| `05-service.yaml` | ClusterIP and LoadBalancer services |
| `06-networkpolicy.yaml` | Network policies for traffic control |
| `07-ingress.yaml` | Ingress configuration for HTTP/HTTPS access |
| `08-configmap-secret.yaml` | ConfigMap and Secret for configuration |
| `09-hpa-pdb.yaml` | Auto-scaling and disruption budget |
| `10-storage.yaml` | StorageClass, PersistentVolume, and PVC definitions |
| `11-secrets.yaml` | Comprehensive secrets for credentials, API keys, TLS, etc. |
| `12-resourcequota.yaml` | Namespace resource limits |
| `13-limitrange.yaml` | Pod and container resource limits |
| `14-priorityclass.yaml` | Pod scheduling priority classes |
| `15-clusterrole.yaml` | Cluster-wide RBAC permissions |
| `16-monitoring.yaml` | Prometheus monitoring and alert rules |
| `17-pod-security.yaml` | Pod security policies |
| `18-statefulset-daemonset-job.yaml` | StatefulSet, DaemonSet, Job, and CronJob |

**Documentation Files**:
- `MANIFEST_INDEX.md` - Complete reference for all manifests
- `QUICKREF.md` - Quick kubectl command reference
- `TROUBLESHOOTING.md` - AKS troubleshooting guide
- `STORAGE_SECRETS_GUIDE.md` - Storage and secrets management
- `VALUES.md` - Configuration values reference
## Prerequisites

- AKS cluster configured and connected (via `az aks get-credentials`)
- `kubectl` CLI installed and configured
- (Optional) cert-manager for TLS certificate management
- (Optional) NGINX ingress controller
- Docker image pushed to Azure Container Registry (ACR)

## Before Deployment

Update the following values in the manifests:

### 1. Container Image ([04-deployment.yaml](04-deployment.yaml#L65))
```yaml
image: myregistry.azurecr.io/myapp:latest  # Update with your image
```

### 2. Domain Names ([07-ingress.yaml](07-ingress.yaml#L35))
```yaml
host: myapp.example.com  # Update with your domain
```

### 3. Resource Limits ([04-deployment.yaml](04-deployment.yaml#L91-L97))
Adjust CPU and memory based on your application:
```yaml
resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 500m
    memory: 512Mi
```
### 6. Storage Configuration ([10-storage.yaml](10-storage.yaml))
Update storage settings for your needs:
```yaml
# Storage class type
skuName: Standard_LRS  # Options: Standard_LRS, Premium_LRS, StandardSSD_LRS

# PVC size
storage: 10Gi  # Adjust based on your application needs
```

### 7. Secrets Configuration ([11-secrets.yaml](11-secrets.yaml))
Important: Replace base64-encoded values with your actual secrets:
```bash
# Generate base64 values
echo -n "your-secret-value" | base64

# For TLS certificates
base64 < your-cert.pem
base64 < your-key.pem
```
**⚠️ IMPORTANT:** Never commit secrets to Git. Use Azure KeyVault for production.
### 4. Replicas ([04-deployment.yaml](04-deployment.yaml#L12))
```yaml
replicas: 3  # Adjust based on your needs
```

### 5. Registry Credentials (if using private registry)
```bash
kubectl create secret docker-registry acr-secret \
  --docker-server=myregistry.azurecr.io \
  --docker-username=<username> \
  --docker-password=<password> \
  --docker-email=<email> \
  -n myapp
```

## Deployment Steps

### Option 1: Deploy All at Once
```bash
# Deploy all manifests
kubectl apply -f .

# Or deploy in specific order
kubectl apply -f 01-namespace.yaml
kubectl apply -f 02-serviceaccount.yaml
kubectl apply -f 03-rbac.yaml
kubectl apply -f 15-clusterrole.yaml
kubectl apply -f 12-resourcequota.yaml
kubectl apply -f 13-limitrange.yaml
kubectl apply -f 14-priorityclass.yaml
kubectl apply -f 17-pod-security.yaml
kubectl apply -f 10-storage.yaml
kubectl apply -f 08-configmap-secret.yaml
kubectl apply -f 11-secrets.yaml
kubectl apply -f 04-deployment.yaml
kubectl apply -f 18-statefulset-daemonset-job.yaml
kubectl apply -f 05-service.yaml
kubectl apply -f 06-networkpolicy.yaml
kubectl apply -f 07-ingress.yaml
kubectl apply -f 09-hpa-pdb.yaml
kubectl apply -f 16-monitoring.yaml
```

### Option 2: Deploy with Kustomize
Create a `kustomization.yaml`:
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - 01-namespace.yaml
  - 02-serviceaccount.yaml
  - 03-rbac.yaml
  - 15-clusterrole.yaml
  - 12-resourcequota.yaml
  - 13-limitrange.yaml
  - 14-priorityclass.yaml
  - 17-pod-security.yaml
  - 10-storage.yaml
  - 08-configmap-secret.yaml
  - 11-secrets.yaml
  - 04-deployment.yaml
  - 18-statefulset-daemonset-job.yaml
  - 05-service.yaml
  - 06-networkpolicy.yaml
  - 07-ingress.yaml
  - 09-hpa-pdb.yaml
  - 16-monitoring.yaml
```

Then apply:
```bash
kubectl apply -k .
```

### Option 3: Deploy with Helm
Convert these manifests into a Helm chart for better management.

## Verification

### Check Deployment Status
```bash
kubectl get all -n myapp
kubectl describe deployment myapp-deployment -n myapp
kubectl logs deployment/myapp-deployment -n myapp
```

### Check Ingress Status
```bash
kubectl get ingress -n myapp
kubectl describe ingress myapp-ingress -n myapp
```

### Check Pod Status
```bash
kubectl get pods -n myapp
kubectl describe pod <pod-name> -n myapp
```

### Test Service
```bash
# Port forward to test
kubectl port-forward svc/myapp-service 8080:80 -n myapp

# In another terminal
curl http://localhost:8080
```

## Common Operations

### Update Image
```bash
kubectl set image deployment/myapp-deployment \
  myapp=myregistry.azurecr.io/myapp:v2.0 \
  -n myapp
```

### Storage Management
```bash
# List storage classes
kubectl get storageclass

# List PVCs
kubectl get pvc -n myapp

# Check PVC usage
kubectl exec -it <pod-name> -n myapp -- df -h /data

# Expand PVC
kubectl patch pvc myapp-data-pvc -p '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}' -n myapp
```

### Secrets Management
```bash
# List secrets
kubectl get secrets -n myapp

# Update secret
kubectl create secret generic myapp-credentials \
  --from-literal=database-password=newpassword \
  --dry-run=client -o yaml | kubectl apply -f - -n myapp

# Decode secret value
kubectl get secret myapp-credentials -o jsonpath='{.data.database-password}' -n myapp | base64 -d
```

For detailed storage and secrets documentation, see [STORAGE_SECRETS_GUIDE.md](STORAGE_SECRETS_GUIDE.md)

### Check Logs
```bash
# View logs from all pods
kubectl logs -f deployment/myapp-deployment -n myapp

# View logs from specific pod
kubectl logs -f <pod-name> -n myapp
```

### Execute Commands in Pod
```bash
kubectl exec -it <pod-name> -n myapp -- /bin/bash
```

### Port Forward
```bash
kubectl port-forward svc/myapp-service 8080:80 -n myapp
```

### Get Resource Usage
```bash
kubectl top nodes
kubectl top pods -n myapp
```

## Troubleshooting

### Pod Stuck in Pending
```bash
kubectl describe pod <pod-name> -n myapp
# Check node resources, labels, affinity constraints
```

### ImagePullBackOff
```bash
# Check image exists in registry
az acr repository show --name myregistry --repository myapp

# Verify credentials
kubectl describe secret acr-secret -n myapp
```

### Ingress Not Working
```bash
kubectl get ingress -n myapp
kubectl describe ingress myapp-ingress -n myapp

# Check ingress controller
kubectl get pods -n ingress-nginx
```

### Network Policy Issues
```bash
# Test connectivity between pods
kubectl exec -it <source-pod> -n myapp -- /bin/bash
# Then try: curl http://destination-pod:8080
```

## Cleanup

### Delete Application
```bash
kubectl delete -f .
```

### Delete Namespace (removes everything)
```bash
kubectl delete namespace myapp
```

## Best Practices Included

✅ **Security**
- Non-root container execution
- Read-only root filesystem options
- RBAC with least privilege
- NetworkPolicy for traffic control
- Pod security context

✅ **Reliability**
- Resource requests and limits
- Liveness and readiness probes
- Pod Disruption Budget
- Rolling updates with health checks
- Anti-affinity for pod distribution

✅ **Scalability**
- HorizontalPodAutoscaler
- Resource-based scaling metrics
- Multiple replicas

✅ **Observability**
- Health check probes
- Prometheus annotations
- Structured logging support

✅ **Production-Ready**
- Proper namespacing
- Service account separation
- Configuration management
- TLS/HTTPS support
- Multiple service types

## Azure-Specific Features

This configuration includes Azure-specific settings:
- ACR image registry reference
- Azure Load Balancer annotations
- Application Gateway ingress controller support (optional)
- AKS-compatible resource limits

## Additional Resources

- [Kubernetes Official Documentation](https://kubernetes.io/docs/)
- [Azure Kubernetes Service Docs](https://docs.microsoft.com/en-us/azure/aks/)
- [NGINX Ingress Controller](https://kubernetes.github.io/ingress-nginx/)
- [cert-manager Documentation](https://cert-manager.io/docs/)
