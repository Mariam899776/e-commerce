#!/bin/bash

# E-Commerce Microservices - API Testing Script
# This script tests all microservice endpoints

set -e

echo "=========================================="
echo "E-Commerce Microservices - API Testing"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Service URLs (using NodePort)
CATALOG_URL="http://localhost:30001"
CART_URL="http://localhost:30002"
ORDER_URL="http://localhost:30003"
PAYMENT_URL="http://localhost:30004"
DASHBOARD_URL="http://localhost:30005"

# Test function
test_endpoint() {
    local method=$1
    local url=$2
    local data=$3
    local description=$4

    echo -e "${YELLOW}Testing: ${description}${NC}"
    echo "  URL: ${method} ${url}"

    if [ -z "$data" ]; then
        response=$(curl -s -X "${method}" "${url}" -H "Content-Type: application/json")
    else
        response=$(curl -s -X "${method}" "${url}" -H "Content-Type: application/json" -d "${data}")
    fi

    echo "  Response: ${response}" | head -c 200
    echo ""
    echo ""
}

# Wait for services to be ready
echo -e "${YELLOW}Waiting for services to be ready...${NC}"
sleep 5

# Test Catalog Service
echo -e "\n${YELLOW}=== CATALOG SERVICE ===${NC}"
test_endpoint "GET" "${CATALOG_URL}/health" "" "Catalog Service Health"
test_endpoint "GET" "${CATALOG_URL}/products" "" "List Products"
test_endpoint "POST" "${CATALOG_URL}/products" '{"name":"Test Product","description":"Test","price":99.99,"stock":10,"category":"Test"}' "Create Product"

# Test Cart Service
echo -e "\n${YELLOW}=== CART SERVICE ===${NC}"
test_endpoint "GET" "${CART_URL}/health" "" "Cart Service Health"
test_endpoint "GET" "${CART_URL}/carts/user123" "" "Get User Cart"
test_endpoint "POST" "${CART_URL}/carts/user123/items" '{"product_id":1,"quantity":2,"price":99.99}' "Add Item to Cart"

# Test Order Service
echo -e "\n${YELLOW}=== ORDER SERVICE ===${NC}"
test_endpoint "GET" "${ORDER_URL}/health" "" "Order Service Health"
test_endpoint "GET" "${ORDER_URL}/orders" "" "List Orders"
test_endpoint "POST" "${ORDER_URL}/orders" '{"user_id":"user123","items":[{"product_id":1,"quantity":2,"price":99.99}],"total_price":199.98,"shipping_address":"123 Main St"}' "Create Order"

# Test Payment Service
echo -e "\n${YELLOW}=== PAYMENT SERVICE ===${NC}"
test_endpoint "GET" "${PAYMENT_URL}/health" "" "Payment Service Health"
test_endpoint "GET" "${PAYMENT_URL}/payments" "" "List Payments"
test_endpoint "POST" "${PAYMENT_URL}/payments" '{"order_id":1,"user_id":"user123","amount":199.98,"method":"credit_card","card_last_four":"4242"}' "Process Payment"

# Test Dashboard
echo -e "\n${YELLOW}=== DASHBOARD ===${NC}"
test_endpoint "GET" "${DASHBOARD_URL}/health" "" "Dashboard Health"
test_endpoint "GET" "${DASHBOARD_URL}/api/orders" "" "Get Orders via Dashboard"
test_endpoint "GET" "${DASHBOARD_URL}/api/stats" "" "Get Dashboard Stats"

echo -e "\n${GREEN}=========================================="
echo "API Testing completed!"
echo "==========================================${NC}"
