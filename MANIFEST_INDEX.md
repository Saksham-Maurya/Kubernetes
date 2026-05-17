# Complete Kubernetes Manifests Index

## Overview

This comprehensive Kubernetes setup includes all essential manifests for deploying production-grade applications to Azure Kubernetes Service (AKS).

## Manifest Files Reference

### Core Infrastructure (Deploy First)

| # | File | Purpose | Type |
|---|------|---------|------|
| 1 | `01-namespace.yaml` | Isolate application resources | Namespace |
| 2 | `02-serviceaccount.yaml` | Create service account for RBAC | ServiceAccount |
| 3 | `03-rbac.yaml` | Define namespace-level permissions | Role, RoleBinding |
| 12 | `12-resourcequota.yaml` | Limit namespace resource consumption | ResourceQuota |
| 13 | `13-limitrange.yaml` | Set pod/container limits | LimitRange |
| 14 | `14-priorityclass.yaml` | Define pod scheduling priority | PriorityClass |
| 15 | `15-clusterrole.yaml` | Define cluster-wide permissions | ClusterRole, ClusterRoleBinding |
| 17 | `17-pod-security.yaml` | Enforce pod security policies | PodSecurityPolicy |

### Storage & Configuration (Deploy Early)

| # | File | Purpose | Type |
|---|------|---------|------|
| 10 | `10-storage.yaml` | Storage classes and PVCs | StorageClass, PersistentVolumeClaim |
| 08 | `08-configmap-secret.yaml` | Application config & basic secrets | ConfigMap, Secret |
| 11 | `11-secrets.yaml` | Comprehensive secrets management | Secret (multiple types) |

### Applications (Deploy After Infrastructure)

| # | File | Purpose | Type |
|---|------|---------|------|
| 04 | `04-deployment.yaml` | Main application deployment | Deployment |
| 18 | `18-statefulset-daemonset-job.yaml` | Stateful apps, node agents, batch jobs | StatefulSet, DaemonSet, Job, CronJob |

### Networking & Access

| # | File | Purpose | Type |
|---|------|---------|------|
| 05 | `05-service.yaml` | Expose application services | Service (ClusterIP, LoadBalancer) |
| 06 | `06-networkpolicy.yaml` | Network traffic control | NetworkPolicy |
| 07 | `07-ingress.yaml` | HTTP/HTTPS external access | Ingress, Certificate |

### Scalability & Reliability

| # | File | Purpose | Type |
|---|------|---------|------|
| 09 | `09-hpa-pdb.yaml` | Auto-scaling and availability | HorizontalPodAutoscaler, PodDisruptionBudget |

### Monitoring & Observability

| # | File | Purpose | Type |
|---|------|---------|------|
| 16 | `16-monitoring.yaml` | Prometheus monitoring & alerts | ServiceMonitor, PrometheusRule, ConfigMap |

---

## Deployment Order

### Recommended Deployment Sequence:

```bash
# Step 1: Namespace & RBAC Foundation
kubectl apply -f 01-namespace.yaml
kubectl apply -f 02-serviceaccount.yaml
kubectl apply -f 03-rbac.yaml
kubectl apply -f 15-clusterrole.yaml

# Step 2: Resource Management
kubectl apply -f 12-resourcequota.yaml
kubectl apply -f 13-limitrange.yaml
kubectl apply -f 14-priorityclass.yaml
kubectl apply -f 17-pod-security.yaml

# Step 3: Storage & Configuration
kubectl apply -f 10-storage.yaml
kubectl apply -f 08-configmap-secret.yaml
kubectl apply -f 11-secrets.yaml

# Step 4: Applications
kubectl apply -f 04-deployment.yaml
kubectl apply -f 18-statefulset-daemonset-job.yaml

# Step 5: Networking
kubectl apply -f 05-service.yaml
kubectl apply -f 06-networkpolicy.yaml
kubectl apply -f 07-ingress.yaml

# Step 6: Scalability & Monitoring
kubectl apply -f 09-hpa-pdb.yaml
kubectl apply -f 16-monitoring.yaml
```

Or deploy all at once:
```bash
kubectl apply -f .
```

---

## Resource Types Included

### Compute Resources
- **Deployment** - Stateless applications
- **StatefulSet** - Stateful applications, databases
- **DaemonSet** - Node-level services
- **Job** - One-time batch tasks
- **CronJob** - Scheduled batch tasks

### Configuration & Secrets
- **ConfigMap** - Application configuration
- **Secret** - Sensitive data (credentials, keys, certificates)

### Networking
- **Service** - ClusterIP, LoadBalancer, NodePort
- **Ingress** - HTTP/HTTPS routing
- **NetworkPolicy** - Traffic control

### Storage
- **StorageClass** - Dynamic provisioning
- **PersistentVolumeClaim** - Storage requests

### RBAC & Security
- **ServiceAccount** - Pod authentication
- **Role** - Namespace permissions
- **RoleBinding** - Assign role to service account
- **ClusterRole** - Cluster-wide permissions
- **ClusterRoleBinding** - Assign cluster role
- **PodSecurityPolicy** - Pod security enforcement

### Resource Management
- **ResourceQuota** - Namespace-level limits
- **LimitRange** - Pod/container-level limits
- **PriorityClass** - Pod scheduling priority
- **PodDisruptionBudget** - Availability during disruptions

### Scaling & Auto-scaling
- **HorizontalPodAutoscaler** - Automatic scaling

### Monitoring & Observability
- **ServiceMonitor** - Prometheus scraping configuration
- **PrometheusRule** - Alert rules

---

## File Size & Complexity Overview

| Category | Files | Complexity | Dependencies |
|----------|-------|-----------|--------------|
| Infrastructure | 8 files | Low | Namespace first |
| Storage | 1 file | Medium | namespace, RBAC |
| Secrets | 1 file | Low | namespace |
| Applications | 2 files | Medium | Storage, Secrets, RBAC |
| Networking | 3 files | High | Services exist |
| Monitoring | 1 file | Medium | Prometheus installed |

---

## Total Manifests: 18 Files

- **Namespaces**: 1
- **Service Accounts**: 1
- **RBAC Objects**: 4 (Role, RoleBinding, ClusterRole, ClusterRoleBinding)
- **Storage Objects**: 3 (StorageClass, PersistentVolumeClaim, VolumeSnapshot)
- **Secrets**: 13+ types
- **Deployments**: 1 (main), 1 (alternative StatefulSet)
- **Jobs**: 1 (Job), 2 (CronJobs)
- **Services**: 2-3 (ClusterIP, LoadBalancer, Headless)
- **Networking**: 1 Ingress, 2 NetworkPolicies
- **Policies**: 3 (ResourceQuota, LimitRange, PodSecurityPolicy)
- **Priority Classes**: 4
- **Monitoring**: 2 (ServiceMonitor, PrometheusRule)
- **Scalability**: 2 (HPA, PDB)

---

## Configuration Customization

Before deployment, update these files with your values:

1. **Image URL** - `04-deployment.yaml` line 65
   ```yaml
   image: myregistry.azurecr.io/myapp:latest
   ```

2. **Domain Names** - `07-ingress.yaml` line 35
   ```yaml
   host: myapp.example.com
   ```

3. **Secrets** - `11-secrets.yaml` (replace all base64 values)
   ```bash
   echo -n "your-value" | base64
   ```

4. **Resource Limits** - `04-deployment.yaml` line 91
   ```yaml
   resources:
     requests:
       cpu: 100m
       memory: 128Mi
   ```

5. **Storage Size** - `10-storage.yaml`
   ```yaml
   storage: 10Gi
   ```

6. **Replicas** - `04-deployment.yaml` line 12
   ```yaml
   replicas: 3
   ```

---

## Verification Commands

```bash
# Check all resources created
kubectl get all -n myapp

# Check specific resource types
kubectl get storageclass
kubectl get pvc -n myapp
kubectl get secrets -n myapp
kubectl get networkpolicies -n myapp
kubectl get priorityclass

# Verify deployment status
kubectl get deployment -n myapp
kubectl get pods -n myapp
kubectl rollout status deployment/myapp-deployment -n myapp

# Check resource usage
kubectl top nodes
kubectl top pods -n myapp

# View logs
kubectl logs deployment/myapp-deployment -n myapp
```

---

## Documentation Files

| File | Purpose |
|------|---------|
| `README.md` | Main deployment guide |
| `QUICKREF.md` | Quick reference for kubectl commands |
| `TROUBLESHOOTING.md` | AKS-specific troubleshooting |
| `STORAGE_SECRETS_GUIDE.md` | Storage and secrets management |
| `VALUES.md` | Configuration values reference |
| `MANIFEST_INDEX.md` | This file - complete manifests index |

---

## Best Practices Implemented

✅ **Security**
- Non-root containers
- Pod security policies
- RBAC with least privilege
- Network policies
- Secret management

✅ **Reliability**
- Resource requests and limits
- Health checks (liveness/readiness)
- Pod disruption budget
- Rolling updates
- Auto-scaling

✅ **Scalability**
- HorizontalPodAutoscaler
- Multiple pod types (Deployment, StatefulSet, DaemonSet)
- Job and CronJob support

✅ **Observability**
- Prometheus monitoring
- Custom alert rules
- Pod metrics
- Event logging

✅ **Resource Management**
- ResourceQuota for namespace limits
- LimitRange for pod/container limits
- Priority classes for scheduling

✅ **Azure/AKS Specific**
- ACR image registry support
- Azure Storage integration
- Azure Load Balancer annotations
- Managed disks for persistence

---

## Common Scenarios

### Running a Scheduled Backup
Use **CronJob** in `18-statefulset-daemonset-job.yaml`

### Running a One-time Data Migration
Use **Job** in `18-statefulset-daemonset-job.yaml`

### Running a Database
Use **StatefulSet** in `18-statefulset-daemonset-job.yaml` with **PVC**

### Monitoring Node Health
Use **DaemonSet** in `18-statefulset-daemonset-job.yaml`

### Restricting Traffic Between Pods
Use **NetworkPolicy** in `06-networkpolicy.yaml`

### Preventing Pod Eviction During Maintenance
Use **PodDisruptionBudget** in `09-hpa-pdb.yaml`

### Auto-scaling Based on CPU/Memory
Use **HorizontalPodAutoscaler** in `09-hpa-pdb.yaml`

---

## Troubleshooting Quick Links

- **Pod pending**: See TROUBLESHOOTING.md → "Pod Stuck in Pending State"
- **ImagePullBackOff**: See TROUBLESHOOTING.md → "ImagePullBackOff Error"
- **CrashLoopBackOff**: See TROUBLESHOOTING.md → "CrashLoopBackOff Error"
- **Storage issues**: See STORAGE_SECRETS_GUIDE.md → "Troubleshooting"
- **Network issues**: See TROUBLESHOOTING.md → "Network Policy Issues"

---

## Additional Resources

- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [Azure Kubernetes Service Docs](https://docs.microsoft.com/en-us/azure/aks/)
- [Kubernetes API Reference](https://kubernetes.io/docs/reference/kubernetes-api/)

---

**Total Configuration Files**: 18 YAML manifests + 6 documentation files
**Production Ready**: ✅ Yes
**Last Updated**: May 17, 2026
