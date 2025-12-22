#!/bin/bash

# Load Docker images into KinD cluster

set -e

echo "=========================================="
echo "Loading Images into KinD Cluster"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CLUSTER_NAME="ecommerce-cluster"
VERSION="${VERSION:-latest}"

# Array of services to load
SERVICES=(
    "catalog-service"
    "cart-service"
    "order-service"
    "payment-service"
)

echo -e "${YELLOW}Loading images into cluster: ${CLUSTER_NAME}${NC}\n"

for service in "${SERVICES[@]}"; do
    echo -e "${YELLOW}Loading ${service}:${VERSION}...${NC}"
    
    kind load docker-image \
        "localhost:5000/${service}:${VERSION}" \
        --name "${CLUSTER_NAME}"
    
    echo -e "${GREEN}✓ ${service} loaded successfully${NC}\n"
done

echo -e "${GREEN}=========================================="
echo "All images loaded successfully!"
echo "==========================================${NC}"
echo -e "\nNext step: Deploy services to Kubernetes"
echo "Run: kubectl apply -f kubernetes/manifests/"
