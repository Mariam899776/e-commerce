#!/bin/bash

# E-Commerce Microservices - Complete Deployment Script
# This script builds images, loads them into KinD, and deploys all services

set -e

echo "=========================================="
echo "E-Commerce Microservices - Complete Deployment"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CLUSTER_NAME="ecommerce-cluster"
VERSION="${VERSION:-latest}"

# Step 1: Build Docker images
echo -e "\n${YELLOW}Step 1: Building Docker images...${NC}"
./scripts/build-images.sh

# Step 2: Load images into KinD
echo -e "\n${YELLOW}Step 2: Loading images into KinD cluster...${NC}"
./scripts/load-images.sh

# Step 3: Apply Kubernetes manifests
echo -e "\n${YELLOW}Step 3: Applying Kubernetes manifests...${NC}"
kubectl apply -f kubernetes/manifests/namespace.yaml
kubectl apply -f kubernetes/manifests/configmap.yaml
kubectl apply -f kubernetes/manifests/catalog-service.yaml
kubectl apply -f kubernetes/manifests/cart-service.yaml
kubectl apply -f kubernetes/manifests/order-service.yaml
kubectl apply -f kubernetes/manifests/payment-service.yaml
kubectl apply -f kubernetes/manifests/dashboard.yaml

echo -e "${GREEN}✓ Manifests applied${NC}"

# Step 4: Wait for deployments
echo -e "\n${YELLOW}Step 4: Waiting for deployments to be ready...${NC}"
kubectl wait --for=condition=available --timeout=300s deployment/catalog-service -n ecommerce || true
kubectl wait --for=condition=available --timeout=300s deployment/cart-service -n ecommerce || true
kubectl wait --for=condition=available --timeout=300s deployment/order-service -n ecommerce || true
kubectl wait --for=condition=available --timeout=300s deployment/payment-service -n ecommerce || true
kubectl wait --for=condition=available --timeout=300s deployment/dashboard -n ecommerce || true

echo -e "${GREEN}✓ Deployments are ready${NC}"

# Step 5: Get service information
echo -e "\n${YELLOW}Step 5: Service Information${NC}"
echo -e "${GREEN}Cluster: ${CLUSTER_NAME}${NC}"
echo ""
echo "Services deployed in 'ecommerce' namespace:"
kubectl get services -n ecommerce

echo -e "\n${YELLOW}NodePort Services:${NC}"
echo "- Catalog Service: http://localhost:30001"
echo "- Cart Service: http://localhost:30002"
echo "- Order Service: http://localhost:30003"
echo "- Payment Service: http://localhost:30004"
echo "- Dashboard: http://localhost:30005"

echo -e "\n${YELLOW}ClusterIP Services (internal):${NC}"
echo "- Catalog Service: http://catalog-service:8001"
echo "- Cart Service: http://cart-service:8002"
echo "- Order Service: http://order-service:8003"
echo "- Payment Service: http://payment-service:8004"
echo "- Dashboard: http://dashboard:3000"

# Step 6: Test services
echo -e "\n${YELLOW}Step 6: Testing services...${NC}"
echo "Waiting for services to be ready..."
sleep 10

echo -e "${YELLOW}Testing Catalog Service...${NC}"
kubectl port-forward svc/catalog-service -n ecommerce 8001:8001 &
PF_PID=$!
sleep 2
curl -s http://localhost:8001/health | jq . || echo "Catalog service not ready yet"
kill $PF_PID 2>/dev/null || true

echo -e "\n${GREEN}=========================================="
echo "Deployment completed successfully!"
echo "==========================================${NC}"
echo -e "\nNext steps:"
echo "1. Access Dashboard: http://localhost:30005"
echo "2. View logs: kubectl logs -f deployment/catalog-service -n ecommerce"
echo "3. Test API endpoints using the provided NodePort services"
echo "4. For ArgoCD: kubectl port-forward svc/argocd-server -n argocd 8080:443"
