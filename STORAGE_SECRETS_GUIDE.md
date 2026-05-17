# Storage and Secrets Configuration Guide

## Storage Overview

This configuration includes three types of storage solutions for Kubernetes:

### 1. **StorageClass**
Defines how storage is provisioned dynamically. Multiple storage classes are provided for different use cases.

#### Available Storage Classes:

**myapp-storage-class** (Standard)
- Type: Standard_LRS (Locally Redundant Storage)
- Use case: General application data, development/testing
- Cost: Low
- Performance: Standard

**myapp-premium-storage-class** (Premium)
- Type: Premium_LRS
- Use case: High-performance applications, databases
- Cost: Higher
- Performance: High (SSD)

**myapp-fileshare-storage-class** (File Share)
- Type: Azure File Share
- Use case: Shared access across multiple pods
- AccessMode: ReadWriteMany
- Use case: Multi-pod applications needing shared storage

### 2. **PersistentVolumeClaim (PVC)**
Requests storage from a StorageClass.

#### Available PVCs:

| PVC Name | Size | Type | Use Case |
|----------|------|------|----------|
| `myapp-data-pvc` | 10Gi | ReadWriteOnce | Application data |
| `myapp-logs-pvc` | 5Gi | ReadWriteOnce | Log files |
| `myapp-shared-pvc` | 20Gi | ReadWriteMany | Shared data across pods |

### 3. **VolumeSnapshot**
Creates point-in-time backups of volumes for disaster recovery.

---

## Secrets Overview

### Secret Types Provided:

#### 1. **Opaque Secrets (Generic)**
For application credentials and sensitive data.

**Secret: myapp-credentials**
- `database-password` - Database credentials
- `api-key` - API keys for external services
- `secret-token` - Application tokens
- `jwt-secret` - JWT signing key

#### 2. **Docker Registry Secret**
For pulling images from private registries (ACR).

**Secret: acr-credentials**
- Registry authentication for Azure Container Registry
- Automatically used as `imagePullSecrets` in deployment

#### 3. **TLS Secret**
For HTTPS and mTLS communication.

**Secret: myapp-tls-secret**
- `tls.crt` - Certificate
- `tls.key` - Private key
- Used for ingress HTTPS

#### 4. **SSH Secret**
For SSH key-based authentication.

**Secret: myapp-ssh-key**
- `ssh-privatekey` - Private SSH key

#### 5. **Database Connection**
For database connection strings.

**Secret: myapp-db-connection**
- `connection-string` - PostgreSQL URI
- `mongodb-uri` - MongoDB connection string
- `mysql-dsn` - MySQL connection string

#### 6. **AWS Credentials**
For AWS services integration.

**Secret: myapp-aws-credentials**
- `aws-access-key-id` - AWS access key
- `aws-secret-access-key` - AWS secret key
- `aws-region` - AWS region

#### 7. **Azure Credentials**
For Azure services integration.

**Secret: myapp-azure-credentials**
- Storage account credentials
- Azure subscription information
- Service principal credentials

#### 8. **OAuth/OIDC Secret**
For OAuth and OpenID Connect authentication.

**Secret: myapp-oauth-secret**
- Client ID and secret
- OAuth redirect URI
- OIDC provider URL

---

## Deployment Integration

The deployment manifest automatically integrates with storage and secrets:

### Volume Mounts in Deployment:
```yaml
volumeMounts:
  - name: app-data         # PVC mount for application data
    mountPath: /data
  - name: app-logs         # PVC mount for logs
    mountPath: /var/log/app
  - name: tls-cert         # Secret mount for TLS
    mountPath: /etc/tls
  - name: app-config       # Secret mount for config
    mountPath: /etc/config
```

### Environment Variables from Secrets:
```yaml
env:
  - name: DATABASE_PASSWORD
    valueFrom:
      secretKeyRef:
        name: myapp-credentials
        key: database-password
  - name: API_KEY
    valueFrom:
      secretKeyRef:
        name: myapp-credentials
        key: api-key
```

### Image Pull Secrets:
```yaml
imagePullSecrets:
  - name: acr-credentials
```

---

## Creating and Managing Secrets

### Method 1: Using kubectl

#### Create from literals:
```bash
kubectl create secret generic myapp-credentials \
  --from-literal=database-password=mypassword \
  --from-literal=api-key=myapikey \
  -n myapp
```

#### Create from file:
```bash
kubectl create secret generic myapp-config \
  --from-file=config.json \
  -n myapp
```

#### Create Docker registry secret:
```bash
kubectl create secret docker-registry acr-credentials \
  --docker-server=myregistry.azurecr.io \
  --docker-username=<username> \
  --docker-password=<password> \
  --docker-email=admin@example.com \
  -n myapp
```

#### Create TLS secret:
```bash
kubectl create secret tls myapp-tls-secret \
  --cert=path/to/tls.crt \
  --key=path/to/tls.key \
  -n myapp
```

### Method 2: Using Manifest Files (Provided)

Apply all secrets at once:
```bash
kubectl apply -f 11-secrets.yaml
```

Apply specific secret:
```bash
kubectl apply -f 11-secrets.yaml -n myapp
```

### Method 3: Using Azure KeyVault

Integrate with Azure Key Vault for centralized secret management:

```bash
# Install Secret Store CSI Driver
helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
helm install csi-secrets-store secrets-store-csi-driver/secrets-store-csi-driver --namespace kube-system

# Install Azure Key Vault provider
helm repo add csi-secrets-store-provider-azure https://azure.github.io/secrets-store-csi-driver-provider-azure/charts
helm install csi-secrets-store-provider-azure csi-secrets-store-provider-azure/csi-secrets-store-provider-azure --namespace kube-system
```

---

## Storage Operations

### Create Storage Resources
```bash
kubectl apply -f 10-storage.yaml
```

### List Storage Classes
```bash
kubectl get storageclass
kubectl describe storageclass myapp-storage-class
```

### List PVCs
```bash
kubectl get pvc -n myapp
kubectl describe pvc myapp-data-pvc -n myapp
```

### Check PVC Usage
```bash
kubectl exec -it <pod-name> -n myapp -- df -h /data
```

### Expand PVC Size
```bash
kubectl patch pvc myapp-data-pvc -p '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}' -n myapp
```

### Create Volume Snapshot
```bash
kubectl apply -f - <<EOF
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: myapp-backup-$(date +%Y%m%d)
  namespace: myapp
spec:
  volumeSnapshotClassName: myapp-snapshot-class
  source:
    persistentVolumeClaimName: myapp-data-pvc
EOF
```

### Restore from Snapshot
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: myapp-data-pvc-restored
  namespace: myapp
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: myapp-storage-class
  dataSource:
    name: myapp-data-snapshot
    kind: VolumeSnapshot
    apiGroup: snapshot.storage.k8s.io
  resources:
    requests:
      storage: 10Gi
EOF
```

---

## Secrets Management

### List Secrets
```bash
kubectl get secrets -n myapp
```

### View Secret (Encoded)
```bash
kubectl get secret myapp-credentials -o yaml -n myapp
```

### Decode Secret Value
```bash
kubectl get secret myapp-credentials -o jsonpath='{.data.database-password}' -n myapp | base64 -d
```

### Update Secret
```bash
# From literal
kubectl create secret generic myapp-credentials \
  --from-literal=database-password=newpassword \
  --dry-run=client -o yaml | kubectl apply -f - -n myapp

# Patch existing
kubectl patch secret myapp-credentials \
  -p '{"data":{"api-key":"'$(echo -n "newkey" | base64)'"}}'  -n myapp
```

### Delete Secret
```bash
kubectl delete secret myapp-credentials -n myapp
```

### Create Secret from File
```bash
# Single file
kubectl create secret generic myapp-config \
  --from-file=config.json -n myapp

# Multiple files
kubectl create secret generic myapp-config \
  --from-file=config/ -n myapp
```

### Mount Secret as File in Pod
```yaml
volumes:
  - name: secret-volume
    secret:
      secretName: myapp-tls-secret
      items:
        - key: tls.crt
          path: cert.pem
        - key: tls.key
          path: key.pem
```

### Reference Secret in Environment Variable
```yaml
env:
  - name: DB_PASSWORD
    valueFrom:
      secretKeyRef:
        name: myapp-credentials
        key: database-password
        optional: false
```

---

## Best Practices

### Storage:
✅ Use appropriate StorageClass for your use case
✅ Set resource requests to prevent over-allocation
✅ Regular snapshots for backup and disaster recovery
✅ Monitor PVC usage with `kubectl top` and resource quotas
✅ Use ReadWriteMany only when necessary (performance impact)
✅ Consider lifecycle policies for old snapshots

### Secrets:
✅ Never commit secrets to version control
✅ Use Azure KeyVault or external secret management
✅ Rotate secrets regularly
✅ Use least privilege access for secret consumption
✅ Enable encryption at rest for etcd (enabled by default in AKS)
✅ Audit secret access logs
✅ Use separate secrets for different environments
✅ Enable secret expiration policies where possible

---

## Troubleshooting

### PVC Stuck in Pending
```bash
kubectl describe pvc myapp-data-pvc -n myapp
# Check for insufficient space, node affinity issues

# Check storage class availability
kubectl get storageclass
kubectl describe storageclass myapp-storage-class
```

### Secret Not Mounted
```bash
# Verify secret exists
kubectl get secret myapp-credentials -n myapp

# Check deployment for correct secret reference
kubectl get deployment myapp-deployment -o yaml -n myapp | grep -A 5 secretKeyRef

# Restart pod to re-mount
kubectl rollout restart deployment/myapp-deployment -n myapp
```

### Storage Performance Issues
```bash
# Check PVC usage
kubectl exec -it <pod-name> -n myapp -- du -sh /data

# Monitor I/O operations
kubectl top pods -n myapp

# Check underlying Azure disk performance
az disk show --ids /subscriptions/{}/resourceGroups/{}/providers/Microsoft.Compute/disks/{}
```

### Secret Decoding Issues
```bash
# Verify secret format
kubectl get secret myapp-credentials -o json -n myapp

# Check if using stringData vs data
# stringData is automatically base64 encoded on creation
# data must be pre-base64 encoded
```

---

## Example: Complete Data Flow

1. **Storage Created** (10-storage.yaml)
   - StorageClass defines provisioning rules
   - PVCs request storage from StorageClass
   - Azure creates physical disks

2. **Secrets Created** (11-secrets.yaml)
   - Secrets stored in etcd (encrypted at rest in AKS)
   - Ready for pod consumption

3. **Deployment Uses Both** (04-deployment.yaml)
   - Mounts PVCs as volumes
   - Injects secrets as environment variables or files
   - Pod can read/write to `/data` and `/var/log/app`
   - Pod has access to database password via env var

4. **Data Persistence**
   - Application writes to `/data` → persisted on Azure disk
   - Logs written to `/var/log/app` → persisted on separate disk
   - Credentials injected from secret → available to app
   - TLS certificates mounted → available at `/etc/tls`

---

## Azure-Specific Notes

### Supported Storage Types:
- **Standard_LRS**: General purpose (HDD)
- **Premium_LRS**: High performance (SSD)
- **StandardSSD_LRS**: Balanced (SSD with standard throughput)
- **UltraSSD_LRS**: Ultra-high performance

### Storage Account Types:
- **StorageV2**: Recommended for general purpose
- **FileStorage**: For premium file shares
- **BlobStorage**: For blob-specific workloads

### Backup Options:
- Azure Backup for VM snapshots
- Velero for Kubernetes backup/restore
- Built-in Volume Snapshots for disk snapshots
- Azure Storage replication for data redundancy
