# E-Commerce Microservices - Quick Reference Guide

Fast lookup guide for common tasks and commands.

## Quick Start (5 minutes)

```bash
# 1. Setup cluster
./scripts/setup-cluster.sh

# 2. Build and deploy
./scripts/deploy.sh

# 3. Access dashboard
# Open http://localhost:30005
```

## Service URLs

| Service | Internal | External |
|---------|----------|----------|
| Catalog | http://catalog-service:8001 | http://localhost:30001 |
| Cart | http://cart-service:8002 | http://localhost:30002 |
| Order | http://order-service:8003 | http://localhost:30003 |
| Payment | http://payment-service:8004 | http://localhost:30004 |
| Dashboard | http://dashboard:3000 | http://localhost:30005 |

## Common Commands

### Cluster Management

```bash
# Create cluster
./scripts/setup-cluster.sh

# Delete cluster
kind delete cluster --name ecommerce-cluster

# Get cluster info
kubectl cluster-info

# Get nodes
kubectl get nodes
```

### Service Management

```bash
# View all services
kubectl get svc -n ecommerce

# View deployments
kubectl get deployments -n ecommerce

# View pods
kubectl get pods -n ecommerce

# View specific pod logs
kubectl logs -f deployment/catalog-service -n ecommerce

# Describe pod
kubectl describe pod pod-name -n ecommerce

# Scale service
kubectl scale deployment catalog-service --replicas=5 -n ecommerce

# Restart service
kubectl rollout restart deployment/catalog-service -n ecommerce
```

### Port Forwarding

```bash
# Forward to Catalog Service
kubectl port-forward svc/catalog-service -n ecommerce 8001:8001

# Forward to Dashboard
kubectl port-forward svc/dashboard -n ecommerce 3000:3000

# Forward to ArgoCD
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

### Testing APIs

```bash
# Health check
curl http://localhost:30001/health

# List products
curl http://localhost:30001/products

# Create product
curl -X POST http://localhost:30001/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Laptop","description":"Test","price":999.99,"stock":10,"category":"Electronics"}'

# Get cart
curl http://localhost:30002/carts/user123

# List orders
curl http://localhost:30003/orders

# Run all tests
./scripts/test-api.sh
```

## API Endpoints Quick Reference

### Catalog Service

```
GET    /health                          - Health check
GET    /products                        - List products
POST   /products                        - Create product
GET    /products/{id}                   - Get product
PUT    /products/{id}                   - Update product
DELETE /products/{id}                   - Delete product
GET    /products/{id}/stock             - Check stock
POST   /products/{id}/reserve           - Reserve stock
```

### Cart Service

```
GET    /health                          - Health check
GET    /carts/{user_id}                 - Get cart
POST   /carts/{user_id}/items           - Add item
PUT    /carts/{user_id}/items/{prod_id} - Update item
DELETE /carts/{user_id}/items/{prod_id} - Remove item
DELETE /carts/{user_id}                 - Clear cart
POST   /carts/{user_id}/checkout        - Checkout
GET    /carts/{user_id}/summary         - Cart summary
```

### Order Service

```
GET    /health                          - Health check
POST   /orders                          - Create order
GET    /orders/{id}                     - Get order
GET    /orders                          - List orders
GET    /orders/user/{user_id}           - User orders
GET    /orders/{id}/status              - Order status
PUT    /orders/{id}/status              - Update status
DELETE /orders/{id}                     - Cancel order
```

### Payment Service

```
GET    /health                          - Health check
POST   /payments                        - Process payment
GET    /payments/{id}                   - Get payment
GET    /payments                        - List payments
GET    /payments/order/{order_id}       - Order payment
GET    /payments/user/{user_id}         - User payments
GET    /payments/{id}/status            - Payment status
PUT    /payments/{id}/status            - Update status
POST   /payments/{id}/refund            - Refund payment
```

### Dashboard

```
GET    /health                          - Health check
GET    /                                - Dashboard UI
GET    /api/orders                      - Fetch orders
GET    /api/orders/{id}                 - Order details
GET    /api/stats                       - Statistics
GET    /api/services/status             - Service health
GET    /api/payments                    - Payments
GET    /api/products                    - Products
```

## Troubleshooting Quick Fixes

### Services Not Starting

```bash
# Check pod logs
kubectl logs -f deployment/service-name -n ecommerce

# Check pod events
kubectl describe pod pod-name -n ecommerce

# Check resource availability
kubectl top nodes
kubectl top pods -n ecommerce
```

### Images Not Found

```bash
# Reload images
./scripts/load-images.sh

# Verify images loaded
docker exec ecommerce-cluster-control-plane crictl images
```

### Cannot Access Service

```bash
# Port forward
kubectl port-forward svc/service-name -n ecommerce local-port:service-port

# Check service status
kubectl get svc -n ecommerce

# Test from within cluster
kubectl exec -it pod-name -n ecommerce -- curl http://service-name:port/health
```

### Database Errors

```bash
# Check volume mounts
kubectl describe pod pod-name -n ecommerce | grep -A 5 "Mounts:"

# Check database file
kubectl exec pod-name -n ecommerce -- ls -la /data/
```

## File Locations

| Component | Location |
|-----------|----------|
| Microservices | `services/*/app.py` |
| Dashboard | `dashboard/server.js` |
| Kubernetes Manifests | `kubernetes/manifests/*.yaml` |
| ArgoCD Config | `kubernetes/argocd/*.yaml` |
| Scripts | `scripts/*.sh` |
| Documentation | `docs/*.md` |
| Requirements | `services/*/requirements.txt` |
| Dockerfiles | `services/*/Dockerfile`, `dashboard/Dockerfile` |

## Configuration Files

| File | Purpose |
|------|---------|
| `kubernetes/kind-config.yaml` | KinD cluster configuration |
| `kubernetes/manifests/configmap.yaml` | Service configuration |
| `kubernetes/manifests/namespace.yaml` | Kubernetes namespace |
| `kubernetes/argocd/application.yaml` | ArgoCD application |
| `kubernetes/argocd/appproject.yaml` | ArgoCD project |

## Environment Variables

### Service Configuration

```bash
# Catalog Service
DB_PATH=/data/catalog.db
LOG_LEVEL=INFO

# Order Service
DB_PATH=/data/orders.db
LOG_LEVEL=INFO

# Dashboard
CATALOG_SERVICE_URL=http://catalog-service:8001
CART_SERVICE_URL=http://cart-service:8002
ORDER_SERVICE_URL=http://order-service:8003
PAYMENT_SERVICE_URL=http://payment-service:8004
PORT=3000
```

## Performance Tuning

### Increase Replicas

```bash
kubectl scale deployment catalog-service --replicas=5 -n ecommerce
```

### Increase Resource Limits

Edit deployment and update:
```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "200m"
  limits:
    memory: "512Mi"
    cpu: "1000m"
```

### Enable Pod Autoscaling

```bash
kubectl autoscale deployment catalog-service -n ecommerce \
  --min=2 --max=10 --cpu-percent=80
```

## Cleanup

```bash
# Delete services
kubectl delete namespace ecommerce

# Delete cluster
kind delete cluster --name ecommerce-cluster

# Remove images
docker rmi localhost:5000/catalog-service:latest
docker rmi localhost:5000/cart-service:latest
docker rmi localhost:5000/order-service:latest
docker rmi localhost:5000/payment-service:latest
docker rmi localhost:5000/dashboard:latest
```

## Documentation

| Document | Purpose |
|----------|---------|
| `README.md` | Project overview and features |
| `PROJECT_SUMMARY.md` | Complete project summary |
| `docs/API_DOCUMENTATION.md` | API reference for all services |
| `docs/ARCHITECTURE.md` | System architecture and design |
| `docs/DEPLOYMENT_GUIDE.md` | Step-by-step deployment guide |
| `QUICK_REFERENCE.md` | This file |

## Useful Links

- **Kubernetes Docs:** https://kubernetes.io/docs/
- **FastAPI Docs:** https://fastapi.tiangolo.com/
- **Express.js Docs:** https://expressjs.com/
- **KinD Docs:** https://kind.sigs.k8s.io/
- **ArgoCD Docs:** https://argo-cd.readthedocs.io/

## Quick Test Workflow

```bash
# 1. Create product
curl -X POST http://localhost:30001/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Test Product","description":"Test","price":99.99,"stock":10,"category":"Test"}'

# 2. Add to cart
curl -X POST http://localhost:30002/carts/user1/items \
  -H "Content-Type: application/json" \
  -d '{"product_id":1,"quantity":2,"price":99.99}'

# 3. Checkout
curl -X POST http://localhost:30002/carts/user1/checkout

# 4. Create order
curl -X POST http://localhost:30003/orders \
  -H "Content-Type: application/json" \
  -d '{"user_id":"user1","items":[{"product_id":1,"quantity":2,"price":99.99}],"total_price":199.98,"shipping_address":"123 Main St"}'

# 5. Process payment
curl -X POST http://localhost:30004/payments \
  -H "Content-Type: application/json" \
  -d '{"order_id":1,"user_id":"user1","amount":199.98,"method":"credit_card","card_last_four":"4242"}'

# 6. View in dashboard
# Open http://localhost:30005
```

---

**Quick Reference Version:** 1.0.0  
**Last Updated:** December 2024
