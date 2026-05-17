#!/bin/bash

# Kubernetes Deployment Script for AKS
# This script helps deploy the application to an AKS cluster

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="myapp"
MANIFEST_DIR="."

echo -e "${YELLOW}Kubernetes Deployment Script${NC}"
echo "=============================="
echo ""

# Function to print colored output
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
log_info "Checking prerequisites..."

if ! command -v kubectl &> /dev/null; then
    log_error "kubectl is not installed"
    exit 1
fi

if ! kubectl cluster-info &> /dev/null; then
    log_error "Not connected to a Kubernetes cluster"
    exit 1
fi

log_info "kubectl version: $(kubectl version --short)"
log_info "Connected cluster: $(kubectl cluster-info | head -1)"
echo ""

# Pre-deployment checks
log_info "Running pre-deployment checks..."

# Check if image exists (optional)
read -p "Enter your ACR image URL (e.g., myregistry.azurecr.io/myapp:latest): " IMAGE_URL
if [ -z "$IMAGE_URL" ]; then
    log_warn "No image URL provided, using default from manifests"
fi

# Update image in deployment if provided
if [ ! -z "$IMAGE_URL" ]; then
    log_info "Updating image URL in deployment manifest..."
    sed -i "s|myregistry.azurecr.io/myapp:latest|$IMAGE_URL|g" $MANIFEST_DIR/04-deployment.yaml
fi

# Ask for domain name
read -p "Enter your domain name (e.g., myapp.example.com): " DOMAIN_NAME
if [ ! -z "$DOMAIN_NAME" ]; then
    log_info "Updating domain name in ingress manifest..."
    sed -i "s|myapp.example.com|$DOMAIN_NAME|g" $MANIFEST_DIR/07-ingress.yaml
fi

echo ""

# Display what will be deployed
log_info "Manifests to be deployed:"
ls -1 $MANIFEST_DIR/*.yaml | grep -E "^[0-9]" | xargs -I {} basename {}

echo ""

# Ask for confirmation
read -p "Continue with deployment? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "Deployment cancelled"
    exit 0
fi

echo ""
log_info "Starting deployment..."
echo ""

# Deploy manifests in order
log_info "Applying manifests..."
kubectl apply -f $MANIFEST_DIR/01-namespace.yaml
sleep 2

kubectl apply -f $MANIFEST_DIR/02-serviceaccount.yaml
kubectl apply -f $MANIFEST_DIR/03-rbac.yaml
kubectl apply -f $MANIFEST_DIR/15-clusterrole.yaml
kubectl apply -f $MANIFEST_DIR/12-resourcequota.yaml
kubectl apply -f $MANIFEST_DIR/13-limitrange.yaml
kubectl apply -f $MANIFEST_DIR/14-priorityclass.yaml
kubectl apply -f $MANIFEST_DIR/17-pod-security.yaml
kubectl apply -f $MANIFEST_DIR/10-storage.yaml
kubectl apply -f $MANIFEST_DIR/08-configmap-secret.yaml
kubectl apply -f $MANIFEST_DIR/11-secrets.yaml
kubectl apply -f $MANIFEST_DIR/04-deployment.yaml
kubectl apply -f $MANIFEST_DIR/18-statefulset-daemonset-job.yaml
kubectl apply -f $MANIFEST_DIR/05-service.yaml
kubectl apply -f $MANIFEST_DIR/06-networkpolicy.yaml
kubectl apply -f $MANIFEST_DIR/07-ingress.yaml
kubectl apply -f $MANIFEST_DIR/09-hpa-pdb.yaml
kubectl apply -f $MANIFEST_DIR/16-monitoring.yaml

echo ""
log_info "Deployment started successfully!"
echo ""

# Wait for deployment
log_info "Waiting for deployment to be ready (this may take a few minutes)..."
kubectl rollout status deployment/myapp-deployment -n $NAMESPACE --timeout=5m

echo ""
log_info "Deployment Status:"
kubectl get all -n $NAMESPACE

echo ""
log_info "Useful commands:"
echo "  - View logs: kubectl logs -f deployment/myapp-deployment -n $NAMESPACE"
echo "  - Port forward: kubectl port-forward svc/myapp-service 8080:80 -n $NAMESPACE"
echo "  - Check ingress: kubectl get ingress -n $NAMESPACE"
echo "  - Describe pod: kubectl describe pod <pod-name> -n $NAMESPACE"
echo "  - Check HPA: kubectl get hpa -n $NAMESPACE"
echo ""

log_info "Deployment complete!"
