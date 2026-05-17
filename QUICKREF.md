# Quick Reference Guide for Kubernetes Operations

## Cluster Information

```bash
# Get cluster info
kubectl cluster-info

# Get cluster version
kubectl version

# Get nodes
kubectl get nodes

# Describe a node
kubectl describe node <node-name>

# Get cluster events
kubectl get events --all-namespaces

# Get metrics (requires metrics-server)
kubectl top nodes
kubectl top pods --all-namespaces
```

## Namespace Operations

```bash
# List namespaces
kubectl get namespaces

# Create namespace
kubectl create namespace myapp

# Set default namespace
kubectl config set-context --current --namespace=myapp

# Delete namespace
kubectl delete namespace myapp
```

## Deployment Operations

```bash
# Get deployments
kubectl get deployments -n myapp

# Describe deployment
kubectl describe deployment myapp-deployment -n myapp

# Logs from deployment
kubectl logs deployment/myapp-deployment -n myapp
kubectl logs -f deployment/myapp-deployment -n myapp  # Follow

# Update image
kubectl set image deployment/myapp-deployment \
  myapp=myregistry.azurecr.io/myapp:v2.0 \
  -n myapp

# Rollout status
kubectl rollout status deployment/myapp-deployment -n myapp

# View rollout history
kubectl rollout history deployment/myapp-deployment -n myapp

# Rollback to previous version
kubectl rollout undo deployment/myapp-deployment -n myapp

# Scale deployment
kubectl scale deployment/myapp-deployment --replicas=5 -n myapp

# Edit deployment
kubectl edit deployment/myapp-deployment -n myapp
```

## Pod Operations

```bash
# List pods
kubectl get pods -n myapp

# Get pods with more details
kubectl get pods -o wide -n myapp

# Describe pod
kubectl describe pod <pod-name> -n myapp

# View pod logs
kubectl logs <pod-name> -n myapp
kubectl logs -f <pod-name> -n myapp  # Follow

# Get logs from multiple pods
kubectl logs -l app=myapp -n myapp

# View logs from previous container (if crashed)
kubectl logs <pod-name> --previous -n myapp

# Execute command in pod
kubectl exec -it <pod-name> -n myapp -- /bin/bash

# Copy file from pod
kubectl cp myapp/<pod-name>:/path/to/file ./local-file

# Copy file to pod
kubectl cp ./local-file myapp/<pod-name>:/path/to/file

# Port forward
kubectl port-forward pod/<pod-name> 8080:8080 -n myapp

# Delete pod
kubectl delete pod <pod-name> -n myapp
```

## Service Operations

```bash
# List services
kubectl get services -n myapp
kubectl get svc -n myapp

# Describe service
kubectl describe service myapp-service -n myapp

# Get service endpoints
kubectl get endpoints myapp-service -n myapp

# Port forward to service
kubectl port-forward svc/myapp-service 8080:80 -n myapp

# Get service IP
kubectl get svc myapp-service -n myapp -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

## Ingress Operations

```bash
# List ingress
kubectl get ingress -n myapp

# Describe ingress
kubectl describe ingress myapp-ingress -n myapp

# Get ingress details
kubectl get ingress myapp-ingress -o yaml -n myapp

# Edit ingress
kubectl edit ingress myapp-ingress -n myapp

# Watch ingress IP
kubectl get ingress -w -n myapp
```

## ConfigMap and Secret Operations

```bash
# List ConfigMaps
kubectl get configmap -n myapp

# View ConfigMap
kubectl get configmap myapp-config -o yaml -n myapp

# Edit ConfigMap
kubectl edit configmap myapp-config -n myapp

# Create ConfigMap from file
kubectl create configmap myapp-config --from-file=config.yaml -n myapp

# Create ConfigMap from literal
kubectl create configmap myapp-config --from-literal=key=value -n myapp

# List secrets
kubectl get secrets -n myapp

# View secret (encoded)
kubectl get secret myapp-secrets -o yaml -n myapp

# Create secret from literal
kubectl create secret generic myapp-secrets \
  --from-literal=password=mypassword \
  -n myapp

# Create docker registry secret
kubectl create secret docker-registry acr-secret \
  --docker-server=myregistry.azurecr.io \
  --docker-username=<username> \
  --docker-password=<password> \
  -n myapp
```

## RBAC Operations

```bash
# List service accounts
kubectl get serviceaccounts -n myapp

# List roles
kubectl get roles -n myapp

# List role bindings
kubectl get rolebindings -n myapp

# Describe role
kubectl describe role myapp-role -n myapp

# Describe role binding
kubectl describe rolebinding myapp-rolebinding -n myapp

# Check permissions (RBAC)
kubectl auth can-i get pods --as=system:serviceaccount:myapp:myapp-sa -n myapp
```

## Network Policy Operations

```bash
# List network policies
kubectl get networkpolicy -n myapp

# Describe network policy
kubectl describe networkpolicy myapp-networkpolicy -n myapp

# View network policy YAML
kubectl get networkpolicy myapp-networkpolicy -o yaml -n myapp
```

## Troubleshooting

```bash
# Get detailed pod information
kubectl describe pod <pod-name> -n myapp

# Check pod events
kubectl get events -n myapp

# Check cluster events
kubectl get events --all-namespaces

# View resource usage
kubectl top pods -n myapp

# Check node capacity and allocatable resources
kubectl describe nodes

# Get pod YAML
kubectl get pod <pod-name> -o yaml -n myapp

# Check deployment status in detail
kubectl describe deployment myapp-deployment -n myapp

# View replica set
kubectl get replicasets -n myapp

# Get resource quotas
kubectl describe resourcequota -n myapp

# Check persistent volumes
kubectl get pv

# Check persistent volume claims
kubectl get pvc -n myapp
```

## Manifest Operations

```bash
# Apply manifest
kubectl apply -f manifest.yaml

# Apply all manifests in directory
kubectl apply -f ./manifests/

# Create from manifest (fails if exists)
kubectl create -f manifest.yaml

# Delete from manifest
kubectl delete -f manifest.yaml

# Validate manifest
kubectl apply -f manifest.yaml --dry-run=client

# View what would be created
kubectl apply -f manifest.yaml --dry-run=client -o yaml

# Check API resources
kubectl api-resources

# Explain resource
kubectl explain deployment.spec
```

## Labels and Selectors

```bash
# Get resources with label
kubectl get pods -l app=myapp -n myapp

# Get resources with multiple labels
kubectl get pods -l app=myapp,version=v1 -n myapp

# Add label to pod
kubectl label pod <pod-name> environment=production -n myapp

# Remove label from pod
kubectl label pod <pod-name> environment- -n myapp

# Label node
kubectl label node <node-name> gpu=true
```

## HPA (Horizontal Pod Autoscaler)

```bash
# List HPA
kubectl get hpa -n myapp

# Describe HPA
kubectl describe hpa myapp-hpa -n myapp

# Watch HPA status
kubectl get hpa -w -n myapp

# View HPA detailed status
kubectl get hpa myapp-hpa -o yaml -n myapp
```

## Useful Aliases

Add these to your `.bashrc` or `.zshrc`:

```bash
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deployment'
alias kl='kubectl logs'
alias kex='kubectl exec -it'
alias kctx='kubectl config current-context'
alias kns='kubectl config set-context --current --namespace'
alias kdesc='kubectl describe'
```

## Resource Management

```bash
# Get resource usage
kubectl top nodes
kubectl top pods -n myapp

# Get resource quotas in namespace
kubectl describe resourcequota -n myapp

# Get limit ranges
kubectl describe limitrange -n myapp
```

## Cleanup

```bash
# Delete resources matching label
kubectl delete pods -l app=myapp -n myapp

# Delete all resources in namespace
kubectl delete all --all -n myapp

# Delete namespace (deletes all resources)
kubectl delete namespace myapp

# Delete specific resource
kubectl delete deployment myapp-deployment -n myapp
kubectl delete service myapp-service -n myapp
```

## Debugging Commands

```bash
# Get detailed logs with timestamps
kubectl logs <pod-name> --timestamps=true -n myapp

# Get logs from last 1 hour
kubectl logs <pod-name> --since=1h -n myapp

# Get logs from last 100 lines
kubectl logs <pod-name> --tail=100 -n myapp

# Get logs from all containers in pod
kubectl logs <pod-name> --all-containers=true -n myapp

# Stream logs from pod
kubectl logs -f <pod-name> -n myapp

# Debug a pod
kubectl run -it --rm debug --image=busybox --restart=Never -- sh -n myapp

# Port forward for debugging
kubectl port-forward <pod-name> 5005:5005 -n myapp

# Exec with different shell
kubectl exec -it <pod-name> -- sh -n myapp
kubectl exec -it <pod-name> -- bash -n myapp

# Check DNS resolution
kubectl exec -it <pod-name> -- nslookup kubernetes.default -n myapp
```
