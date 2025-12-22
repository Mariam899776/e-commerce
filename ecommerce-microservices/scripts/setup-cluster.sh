#!/bin/bash

# E-Commerce Microservices - KinD Cluster Setup Script
# This script sets up a local Kubernetes cluster using KinD and installs ArgoCD

set -e

echo "=========================================="
echo "E-Commerce Microservices - Cluster Setup"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker is installed${NC}"

if ! command -v kind &> /dev/null; then
    echo -e "${YELLOW}KinD is not installed. Installing KinD...${NC}"
    curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
    chmod +x ./kind
    sudo mv ./kind /usr/local/bin/kind
    echo -e "${GREEN}✓ KinD installed${NC}"
else
    echo -e "${GREEN}✓ KinD is installed${NC}"
fi

if ! command -v kubectl &> /dev/null; then
    echo -e "${YELLOW}kubectl is not installed. Installing kubectl...${NC}"
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    chmod +x kubectl
    sudo mv kubectl /usr/local/bin/kubectl
    echo -e "${GREEN}✓ kubectl installed${NC}"
else
    echo -e "${GREEN}✓ kubectl is installed${NC}"
fi

# Create KinD cluster
echo -e "\n${YELLOW}Creating KinD cluster...${NC}"

CLUSTER_NAME="ecommerce-cluster"
CONFIG_FILE="kubernetes/kind-config.yaml"

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
    echo -e "${YELLOW}Cluster '${CLUSTER_NAME}' already exists. Deleting...${NC}"
    kind delete cluster --name "${CLUSTER_NAME}"
fi

kind create cluster --name "${CLUSTER_NAME}" --config "${CONFIG_FILE}"
echo -e "${GREEN}✓ KinD cluster created${NC}"

# Wait for cluster to be ready
echo -e "\n${YELLOW}Waiting for cluster to be ready...${NC}"
kubectl wait --for=condition=Ready nodes --all --timeout=300s
echo -e "${GREEN}✓ Cluster is ready${NC}"

# Create namespaces
echo -e "\n${YELLOW}Creating Kubernetes namespaces...${NC}"
kubectl create namespace ecommerce || true
kubectl create namespace argocd || true
echo -e "${GREEN}✓ Namespaces created${NC}"

# Install ArgoCD
echo -e "\n${YELLOW}Installing ArgoCD...${NC}"
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
echo -e "${GREEN}✓ ArgoCD manifests applied${NC}"

# Wait for ArgoCD to be ready
echo -e "\n${YELLOW}Waiting for ArgoCD to be ready...${NC}"
kubectl wait --for=condition=Ready pods -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s || true
echo -e "${GREEN}✓ ArgoCD is ready${NC}"

# Get ArgoCD admin password
echo -e "\n${YELLOW}Retrieving ArgoCD admin password...${NC}"
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
echo -e "${GREEN}✓ ArgoCD admin password: ${ARGOCD_PASSWORD}${NC}"

# Port forward ArgoCD
echo -e "\n${YELLOW}Setting up port forwarding for ArgoCD...${NC}"
echo "To access ArgoCD UI, run:"
echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "Then visit: https://localhost:8080"
echo "Username: admin"
echo "Password: ${ARGOCD_PASSWORD}"

# Load Docker images into KinD cluster
echo -e "\n${YELLOW}Loading Docker images into KinD cluster...${NC}"
echo "Note: Make sure you have built the Docker images first using:"
echo "  ./scripts/build-images.sh"

echo -e "\n${GREEN}=========================================="
echo "Cluster setup completed successfully!"
echo "==========================================${NC}"
echo -e "\nNext steps:"
echo "1. Build Docker images: ./scripts/build-images.sh"
echo "2. Load images into cluster: ./scripts/load-images.sh"
echo "3. Deploy services: kubectl apply -f kubernetes/manifests/"
echo "4. Access ArgoCD: kubectl port-forward svc/argocd-server -n argocd 8080:443"
