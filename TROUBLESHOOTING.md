# AKS Deployment Troubleshooting Guide

## Common Issues and Solutions

### 1. Pod Stuck in Pending State

**Symptoms:** Pod is created but not scheduled to any node.

**Diagnosis:**
```bash
kubectl describe pod <pod-name> -n myapp
```

Look for events like:
- `InsufficientResources` - Not enough CPU/Memory on nodes
- `HostUnreachable` - Node is down
- `Unschedulable` - Label/affinity/taint issues

**Solutions:**

```bash
# Check node resources
kubectl top nodes
kubectl describe nodes

# Check if node is ready
kubectl get nodes -o wide

# Check pod resource requests
kubectl get pod <pod-name> -o yaml -n myapp | grep -A 5 resources:

# Reduce resource requests if needed
kubectl set resources deployment myapp-deployment \
  --requests=cpu=50m,memory=64Mi -n myapp

# Check for node affinity issues
kubectl describe pod <pod-name> -n myapp | grep -i affinity
```

---

### 2. ImagePullBackOff Error

**Symptoms:** Pod fails with `ImagePullBackOff` or `ErrImagePull`

**Diagnosis:**
```bash
kubectl describe pod <pod-name> -n myapp
```

Look for:
- Image not found in registry
- Invalid credentials
- Image pull rate limit exceeded

**Solutions:**

```bash
# Verify image exists in ACR
az acr repository show --name myregistry --repository myapp

# Check image tag
az acr repository show-tags --name myregistry --repository myapp

# Check credentials secret
kubectl get secret acr-secret -n myapp -o yaml

# Create/update credentials
kubectl create secret docker-registry acr-secret \
  --docker-server=myregistry.azurecr.io \
  --docker-username=<username> \
  --docker-password=<password> \
  --dry-run=client -o yaml | kubectl apply -f - -n myapp

# Verify pod can access registry
kubectl auth can-i get secrets -n myapp

# Restart pod to retry pull
kubectl rollout restart deployment/myapp-deployment -n myapp
```

---

### 3. CrashLoopBackOff Error

**Symptoms:** Container starts but crashes immediately and restarts repeatedly.

**Diagnosis:**
```bash
# View crash logs
kubectl logs <pod-name> -n myapp --previous

# Get pod events
kubectl describe pod <pod-name> -n myapp

# Check exit code
kubectl get pod <pod-name> -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}' -n myapp
```

**Common Exit Codes:**
- `0` - Clean exit
- `1` - General error
- `127` - Command not found
- `128+` - Signal error

**Solutions:**

```bash
# View full logs
kubectl logs <pod-name> -n myapp -c <container-name>

# Follow logs in real-time
kubectl logs -f <pod-name> -n myapp

# Get more verbose logs
kubectl logs <pod-name> -n myapp --all-containers=true

# Check if command exists in image
kubectl run -it --rm debug \
  --image=myregistry.azurecr.io/myapp:latest \
  --restart=Never -- /bin/sh -n myapp

# Increase logging in deployment
kubectl edit deployment myapp-deployment -n myapp
# Set environment variable: LOG_LEVEL: DEBUG

# Check liveness/readiness probe configuration
kubectl get deployment myapp-deployment -o yaml -n myapp | grep -A 10 "livenessProbe:"
```

---

### 4. Ingress Not Accessible

**Symptoms:** Service works but Ingress IP is not responding.

**Diagnosis:**
```bash
# Check ingress status
kubectl get ingress -n myapp
kubectl describe ingress myapp-ingress -n myapp

# Check for pending IP
kubectl get ingress -n myapp -o wide

# Verify ingress controller
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
```

**Solutions:**

```bash
# Install/verify NGINX ingress controller
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install nginx-ingress ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace

# Check ingress controller logs
kubectl logs -n ingress-nginx deployment/nginx-ingress-ingress-nginx-controller

# Test ingress service
kubectl get svc -n ingress-nginx

# Port forward to test
kubectl port-forward svc/nginx-ingress-ingress-nginx-controller 80:80 -n ingress-nginx

# Check ingress annotation compatibility
kubectl get ingress myapp-ingress -o yaml -n myapp | grep annotations:

# Verify service exists and has endpoints
kubectl get svc myapp-service -n myapp
kubectl get endpoints myapp-service -n myapp
```

---

### 5. Application Timeout/Slow Response

**Symptoms:** Requests to application timeout or are very slow.

**Diagnosis:**
```bash
# Check pod resource usage
kubectl top pods -n myapp

# Check node resource usage
kubectl top nodes

# Check HPA status (if enabled)
kubectl get hpa -n myapp
kubectl describe hpa myapp-hpa -n myapp

# Check network policies
kubectl get networkpolicy -n myapp
kubectl describe networkpolicy myapp-networkpolicy -n myapp
```

**Solutions:**

```bash
# Increase resource limits
kubectl set resources deployment myapp-deployment \
  --limits=cpu=1000m,memory=1Gi -n myapp

# Check if HPA is scaling
kubectl get hpa myapp-hpa -n myapp -o wide

# Manually scale if needed
kubectl scale deployment myapp-deployment --replicas=5 -n myapp

# Check network policy for bottlenecks
kubectl describe networkpolicy myapp-networkpolicy -n myapp

# Port forward and test locally
kubectl port-forward svc/myapp-service 8080:80 -n myapp

# Test from within cluster
kubectl run -it --rm debug --image=curlimages/curl --restart=Never -- \
  curl http://myapp-service -n myapp
```

---

### 6. DNS Resolution Issues

**Symptoms:** Pod cannot resolve service names or domains.

**Diagnosis:**
```bash
# Test DNS from pod
kubectl exec -it <pod-name> -n myapp -- nslookup kubernetes.default
kubectl exec -it <pod-name> -n myapp -- nslookup myapp-service

# Check DNS configuration
kubectl get svc -n kube-system | grep dns

# Check CoreDNS logs
kubectl logs -n kube-system deployment/coredns
```

**Solutions:**

```bash
# Use fully qualified domain name
curl http://myapp-service.myapp.svc.cluster.local

# Restart CoreDNS
kubectl rollout restart deployment/coredns -n kube-system

# Check DNS endpoints
kubectl get endpoints -n kube-system kube-dns

# Restart pod to clear DNS cache
kubectl delete pod <pod-name> -n myapp
```

---

### 7. Network Policy Blocking Traffic

**Symptoms:** Pods cannot communicate even though services are running.

**Diagnosis:**
```bash
# Get network policies
kubectl get networkpolicy -n myapp

# Test connectivity
kubectl exec -it <pod-name> -n myapp -- ping <target-pod-ip>
kubectl exec -it <pod-name> -n myapp -- curl http://<target-service>
```

**Solutions:**

```bash
# Temporarily disable network policy to test
kubectl delete networkpolicy myapp-deny-all-ingress -n myapp

# Check network policy rules
kubectl get networkpolicy myapp-networkpolicy -o yaml -n myapp

# Verify pod labels match selectors
kubectl get pods --show-labels -n myapp

# Add ingress rule if needed
kubectl patch networkpolicy myapp-networkpolicy -n myapp -p \
  '{"spec":{"ingress":[{"from":[{"podSelector":{"matchLabels":{"app":"test"}}}]}]}}'
```

---

### 8. Certificate/TLS Issues with Ingress

**Symptoms:** Ingress works with HTTP but HTTPS returns errors or cert is invalid.

**Diagnosis:**
```bash
# Check secret exists
kubectl get secret myapp-tls-cert -n myapp

# Check certificate details
kubectl get secret myapp-tls-cert -o jsonpath='{.data.tls\.crt}' -n myapp | base64 -d | openssl x509 -text

# Check cert-manager if using it
kubectl get certificate -n myapp
kubectl describe certificate myapp-tls-cert -n myapp
```

**Solutions:**

```bash
# Install cert-manager if not present
helm repo add jetstack https://charts.jetstack.io
helm repo update
helm install cert-manager jetstack/cert-manager \
  --namespace cert-manager --create-namespace \
  --set installCRDs=true

# Create ClusterIssuer for Let's Encrypt
cat <<EOF | kubectl apply -f -
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: admin@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: nginx
EOF

# Check cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager

# Force certificate renewal
kubectl delete certificate myapp-tls-cert -n myapp
kubectl apply -f 07-ingress.yaml -n myapp
```

---

### 9. RBAC Permission Issues

**Symptoms:** Pod cannot access Kubernetes API or gets `forbidden` errors.

**Diagnosis:**
```bash
# Check service account
kubectl get sa -n myapp
kubectl get rolebinding -n myapp

# Test permissions
kubectl auth can-i get pods --as=system:serviceaccount:myapp:myapp-sa -n myapp

# Check role permissions
kubectl get role myapp-role -o yaml -n myapp
```

**Solutions:**

```bash
# Add missing permission
kubectl edit role myapp-role -n myapp
# Add to rules section:
# - apiGroups: [""]
#   resources: ["pods"]
#   verbs: ["get", "list"]

# Or recreate role binding
kubectl delete rolebinding myapp-rolebinding -n myapp
kubectl apply -f 03-rbac.yaml -n myapp

# Test after changes
kubectl auth can-i get pods --as=system:serviceaccount:myapp:myapp-sa -n myapp
```

---

### 10. Disk Space Issues

**Symptoms:** Pod evicted or container cannot write files.

**Diagnosis:**
```bash
# Check node disk usage
kubectl describe nodes

# Check pod events
kubectl describe pod <pod-name> -n myapp

# Check available disk on node
kubectl get nodes -o json | jq '.items[].status.allocatable'
```

**Solutions:**

```bash
# Clean up old images on nodes
kubectl debug node/<node-name> -it --image=ubuntu

# Increase volume size if using persistent storage
kubectl edit pvc <pvc-name> -n myapp

# Implement log rotation in deployment
kubectl set env deployment/myapp-deployment LOG_ROTATION=true -n myapp

# Check and increase storage if needed
kubectl get pv
kubectl get pvc -n myapp
```

---

## Useful Debug Commands

```bash
# Create debug pod
kubectl run -it --rm debug --image=nicolaka/netshoot --restart=Never -n myapp -- bash

# Debug networking
kubectl debug node/<node-name> -it --image=ubuntu

# Get full resource information
kubectl get all -n myapp -o wide

# Export resources for backup
kubectl get all -n myapp -o yaml > backup.yaml

# Watch resource changes
kubectl get pods -n myapp -w

# Check events in real-time
kubectl get events -n myapp -w
```

---

## AKS-Specific Commands

```bash
# Get AKS cluster information
az aks show --resource-group myResourceGroup --name myCluster

# Get cluster credentials
az aks get-credentials --resource-group myResourceGroup --name myCluster

# Scale cluster nodes
az aks scale --resource-group myResourceGroup --name myCluster --node-count 5

# Enable monitoring
az aks enable-addons --resource-group myResourceGroup --name myCluster --addons monitoring

# Check container logs via Azure
az container logs --resource-group myResourceGroup --name <container>

# Get managed identity info
az aks show --resource-group myResourceGroup --name myCluster --query identity
```

---

## Quick Cleanup Commands

```bash
# Delete all pods in namespace
kubectl delete pods --all -n myapp

# Delete deployment
kubectl delete deployment myapp-deployment -n myapp

# Delete service
kubectl delete svc myapp-service -n myapp

# Delete namespace (removes everything)
kubectl delete namespace myapp

# Reset to clean state
kubectl delete all --all -n myapp
```
