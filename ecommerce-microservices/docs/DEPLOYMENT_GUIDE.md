# E-Commerce Microservices - Deployment Guide

Complete step-by-step guide for deploying the e-commerce microservices platform on a local Kubernetes cluster using KinD.

## Prerequisites

Before starting the deployment, ensure you have the following tools installed:

### Required Tools

**Docker** - Container runtime for building and running images
```bash
# Verify Docker installation
docker --version
# Expected output: Docker version 20.10.x or higher
```

**kubectl** - Kubernetes command-line tool
```bash
# Verify kubectl installation
kubectl version --client
# Expected output: Client Version: v1.28.x or higher
```

**KinD** - Kubernetes in Docker for local cluster creation
```bash
# Verify KinD installation
kind version
# Expected output: kind v0.20.x or higher
```

**curl** - For testing API endpoints
```bash
# Verify curl installation
curl --version
```

**jq** (optional) - For JSON processing
```bash
# Verify jq installation
jq --version
```

## Deployment Steps

### Step 1: Prepare the Environment

Navigate to the project directory and verify the structure:

```bash
cd ecommerce-microservices
ls -la
# Expected output:
# drwxr-xr-x  services/
# drwxr-xr-x  kubernetes/
# drwxr-xr-x  dashboard/
# drwxr-xr-x  scripts/
# drwxr-xr-x  docs/
# -rw-r--r--  README.md
```

Verify all scripts are executable:

```bash
chmod +x scripts/*.sh
ls -la scripts/
```

### Step 2: Create KinD Cluster

Create a local Kubernetes cluster with the provided configuration:

```bash
./scripts/setup-cluster.sh
```

This script performs the following actions:

- Checks for required tools (Docker, kubectl, KinD)
- Installs missing tools if necessary
- Creates a KinD cluster named `ecommerce-cluster`
- Installs ArgoCD in the `argocd` namespace
- Creates the `ecommerce` namespace for services
- Displays ArgoCD admin credentials

**Expected Output:**
```
==========================================
E-Commerce Microservices - Cluster Setup
==========================================

✓ Docker is installed
✓ KinD is installed
✓ kubectl is installed

Creating KinD cluster...
✓ KinD cluster created

Waiting for cluster to be ready...
✓ Cluster is ready

Creating Kubernetes namespaces...
✓ Namespaces created

Installing ArgoCD...
✓ ArgoCD manifests applied

Waiting for ArgoCD to be ready...
✓ ArgoCD is ready

Retrieving ArgoCD admin password...
✓ ArgoCD admin password: <password>

==========================================
Cluster setup completed successfully!
==========================================
```

**Verify Cluster Creation:**

```bash
# List KinD clusters
kind get clusters
# Expected output: ecommerce-cluster

# Get cluster nodes
kubectl get nodes
# Expected output:
# NAME                            STATUS   ROLES           AGE   VERSION
# ecommerce-cluster-control-plane Ready    control-plane   1m    v1.28.0
# ecommerce-cluster-worker        Ready    <none>          1m    v1.28.0
# ecommerce-cluster-worker2       Ready    <none>          1m    v1.28.0
```

### Step 3: Build Docker Images

Build Docker images for all microservices and the dashboard:

```bash
./scripts/build-images.sh
```

This script builds images for:
- Catalog Service
- Cart Service
- Order Service
- Payment Service
- Dashboard

**Expected Output:**
```
==========================================
Building Docker Images
==========================================

Building images with registry: localhost:5000
Version tag: latest

Building catalog-service...
✓ catalog-service built successfully

Building cart-service...
✓ cart-service built successfully

Building order-service...
✓ order-service built successfully

Building payment-service...
✓ payment-service built successfully

Building dashboard...
✓ dashboard built successfully

==========================================
All images built successfully!
==========================================
```

**Verify Image Building:**

```bash
# List Docker images
docker images | grep -E "catalog|cart|order|payment|dashboard"
# Expected output: Images with tag 'latest'
```

### Step 4: Load Images into KinD Cluster

Load the built Docker images into the KinD cluster:

```bash
./scripts/load-images.sh
```

This makes the images available to the Kubernetes cluster without requiring a Docker registry.

**Expected Output:**
```
==========================================
Loading Images into KinD Cluster
==========================================

Loading images into cluster: ecommerce-cluster

Loading catalog-service:latest...
✓ catalog-service loaded successfully

Loading cart-service:latest...
✓ cart-service loaded successfully

Loading order-service:latest...
✓ order-service loaded successfully

Loading payment-service:latest...
✓ payment-service loaded successfully

Loading dashboard:latest...
✓ dashboard loaded successfully

==========================================
All images loaded successfully!
==========================================
```

**Verify Image Loading:**

```bash
# Check images in KinD cluster
docker exec ecommerce-cluster-control-plane crictl images | grep -E "catalog|cart|order|payment|dashboard"
```

### Step 5: Deploy Services to Kubernetes

Deploy all microservices and the dashboard using the complete deployment script:

```bash
./scripts/deploy.sh
```

This script performs the following actions:

- Builds Docker images
- Loads images into KinD cluster
- Applies Kubernetes manifests
- Waits for deployments to be ready
- Displays service information and access URLs

**Expected Output:**
```
==========================================
E-Commerce Microservices - Complete Deployment
==========================================

Step 1: Building Docker images...
✓ Images built successfully

Step 2: Loading images into KinD cluster...
✓ Images loaded successfully

Step 3: Applying Kubernetes manifests...
✓ Manifests applied

Step 4: Waiting for deployments to be ready...
✓ Deployments are ready

Step 5: Service Information
Cluster: ecommerce-cluster

Services deployed in 'ecommerce' namespace:
NAME                    TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)
catalog-service         ClusterIP   10.96.x.x       <none>        8001/TCP
cart-service            ClusterIP   10.96.x.x       <none>        8002/TCP
order-service           ClusterIP   10.96.x.x       <none>        8003/TCP
payment-service         ClusterIP   10.96.x.x       <none>        8004/TCP
dashboard               ClusterIP   10.96.x.x       <none>        3000/TCP

NodePort Services (external):
- Catalog Service: http://localhost:30001
- Cart Service: http://localhost:30002
- Order Service: http://localhost:30003
- Payment Service: http://localhost:30004
- Dashboard: http://localhost:30005

==========================================
Deployment completed successfully!
==========================================
```

**Verify Deployments:**

```bash
# Check deployment status
kubectl get deployments -n ecommerce
# Expected output: All deployments with READY status

# Check pods status
kubectl get pods -n ecommerce
# Expected output: All pods in Running state

# Check services
kubectl get services -n ecommerce
# Expected output: All services with appropriate ClusterIP and NodePort
```

### Step 6: Verify Service Health

Check that all services are healthy and responding:

```bash
# Test Catalog Service
curl http://localhost:30001/health | jq .

# Test Cart Service
curl http://localhost:30002/health | jq .

# Test Order Service
curl http://localhost:30003/health | jq .

# Test Payment Service
curl http://localhost:30004/health | jq .

# Test Dashboard
curl http://localhost:30005/health | jq .
```

**Expected Response:**
```json
{
  "status": "healthy",
  "service": "service-name",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

### Step 7: Access the Dashboard

Open your web browser and navigate to the Order Tracking Dashboard:

```
http://localhost:30005
```

The dashboard should display:
- Service health status for all microservices
- Real-time order statistics
- Recent orders with filtering options
- Auto-refreshing data every 10 seconds

## Testing the System

### Run Automated API Tests

Execute the comprehensive API testing script:

```bash
./scripts/test-api.sh
```

This tests all service endpoints and verifies correct responses.

### Manual API Testing

Test the complete order flow manually:

**1. Create a Product:**

```bash
curl -X POST http://localhost:30001/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Laptop",
    "description": "High-performance laptop",
    "price": 999.99,
    "stock": 10,
    "category": "Electronics"
  }' | jq .
```

**2. Add Item to Cart:**

```bash
curl -X POST http://localhost:30002/carts/user123/items \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": 1,
    "quantity": 2,
    "price": 999.99
  }' | jq .
```

**3. Checkout Cart:**

```bash
curl -X POST http://localhost:30002/carts/user123/checkout \
  -H "Content-Type: application/json" | jq .
```

**4. Create Order:**

```bash
curl -X POST http://localhost:30003/orders \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "user123",
    "items": [{"product_id": 1, "quantity": 2, "price": 999.99}],
    "total_price": 1999.98,
    "shipping_address": "123 Main St, City, State 12345"
  }' | jq .
```

**5. Process Payment:**

```bash
curl -X POST http://localhost:30004/payments \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": 1,
    "user_id": "user123",
    "amount": 1999.98,
    "method": "credit_card",
    "card_last_four": "4242"
  }' | jq .
```

**6. Update Order Status:**

```bash
curl -X PUT http://localhost:30003/orders/1/status \
  -H "Content-Type: application/json" \
  -d '{"status": "confirmed"}' | jq .
```

**7. View Dashboard:**

Open http://localhost:30005 to see the order reflected in the dashboard.

## ArgoCD Setup (Optional)

### Access ArgoCD UI

Set up port forwarding to access the ArgoCD web interface:

```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443 &
```

Navigate to `https://localhost:8080` in your web browser.

### Login Credentials

- **Username:** admin
- **Password:** (displayed during cluster setup, or retrieve with):

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Configure Git Repository

To enable GitOps deployment:

1. Fork the project repository to your GitHub account
2. Update the ArgoCD Application manifest with your repository URL:

```yaml
source:
  repoURL: https://github.com/your-username/ecommerce-microservices
```

3. Apply the updated manifest:

```bash
kubectl apply -f kubernetes/argocd/application.yaml
```

## Troubleshooting

### Issue: Pods Not Starting

**Symptoms:** Pods remain in Pending or CrashLoopBackOff state.

**Solution:**

```bash
# Check pod logs
kubectl logs -f pod-name -n ecommerce

# Describe pod for events
kubectl describe pod pod-name -n ecommerce

# Check resource availability
kubectl top nodes
kubectl top pods -n ecommerce
```

### Issue: Service Not Accessible

**Symptoms:** Cannot reach service at localhost:port.

**Solution:**

```bash
# Verify service is running
kubectl get svc -n ecommerce

# Check port forwarding
kubectl port-forward svc/service-name -n ecommerce local-port:service-port

# Test from within cluster
kubectl exec -it pod-name -n ecommerce -- curl http://service-name:port/health
```

### Issue: Image Pull Errors

**Symptoms:** ImagePullBackOff errors in pod events.

**Solution:**

```bash
# Verify images are loaded
docker exec ecommerce-cluster-control-plane crictl images

# Reload images if necessary
./scripts/load-images.sh

# Check image names in manifests match loaded images
grep "image:" kubernetes/manifests/*.yaml
```

### Issue: Database Connection Errors

**Symptoms:** Database-related errors in service logs.

**Solution:**

```bash
# Verify volume mounts
kubectl describe pod pod-name -n ecommerce | grep -A 5 "Mounts:"

# Check volume status
kubectl get pvc -n ecommerce

# Verify database file exists
kubectl exec pod-name -n ecommerce -- ls -la /data/
```

## Cleanup

To remove all deployed services and the KinD cluster:

```bash
# Delete all services
kubectl delete namespace ecommerce

# Delete KinD cluster
kind delete cluster --name ecommerce-cluster

# Remove Docker images (optional)
docker rmi localhost:5000/catalog-service:latest
docker rmi localhost:5000/cart-service:latest
docker rmi localhost:5000/order-service:latest
docker rmi localhost:5000/payment-service:latest
docker rmi localhost:5000/dashboard:latest
```

## Performance Tuning

### Increase Resource Limits

For better performance, increase resource allocations:

```bash
# Edit deployment
kubectl edit deployment catalog-service -n ecommerce

# Update resources section:
resources:
  requests:
    memory: "256Mi"
    cpu: "200m"
  limits:
    memory: "512Mi"
    cpu: "1000m"
```

### Enable Pod Autoscaling

Create a Horizontal Pod Autoscaler:

```bash
kubectl autoscale deployment catalog-service -n ecommerce \
  --min=2 --max=10 --cpu-percent=80
```

## Next Steps

After successful deployment:

1. **Explore the Dashboard** - Monitor orders and service health
2. **Test APIs** - Use the provided testing scripts
3. **Review Logs** - Check service logs for any issues
4. **Configure GitOps** - Set up ArgoCD for automated deployments
5. **Implement Monitoring** - Add Prometheus and Grafana for metrics
6. **Add Security** - Implement authentication and authorization

---

**Author:** Manus AI  
**Last Updated:** December 2024  
**Version:** 1.0.0
