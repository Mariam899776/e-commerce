#!/bin/bash

# Build Docker images for all microservices

set -e

echo "=========================================="
echo "Building Docker Images"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

REGISTRY="${REGISTRY:-localhost:5000}"
VERSION="${VERSION:-latest}"

# Array of services to build
SERVICES=(
    "catalog-service:8001"
    "cart-service:8002"
    "order-service:8003"
    "payment-service:8004"
)

echo -e "${YELLOW}Building images with registry: ${REGISTRY}${NC}"
echo -e "${YELLOW}Version tag: ${VERSION}${NC}\n"

for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port <<< "$service_info"
    
    echo -e "${YELLOW}Building ${service}...${NC}"
    
    docker build \
        -t "${REGISTRY}/${service}:${VERSION}" \
        -f "services/${service}/Dockerfile" \
        "services/${service}"
    
    echo -e "${GREEN}✓ ${service} built successfully${NC}\n"
done

echo -e "${GREEN}=========================================="
echo "All images built successfully!"
echo "==========================================${NC}"
echo -e "\nNext step: Load images into KinD cluster"
echo "Run: ./scripts/load-images.sh"
