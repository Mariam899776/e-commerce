# E-Commerce Microservices Platform - Architecture Documentation

## System Overview

The e-commerce microservices platform is a cloud-native, distributed system designed for scalability, maintainability, and independent deployment of services. The architecture follows microservices principles with clear separation of concerns and well-defined service boundaries.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     Client Applications                          │
│                   (Web, Mobile, Desktop)                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│              Order Tracking Dashboard (Port 3000)                │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Express.js Server with EJS Templates                    │   │
│  │  - Real-time order monitoring                            │   │
│  │  - Service health status                                 │   │
│  │  - Dashboard statistics and analytics                    │   │
│  └──────────────────────────────────────────────────────────┘   │
└────────────────────────┬────────────────────────────────────────┘
                         │
        ┌────────────────┼────────────────┐
        │                │                │
        ▼                ▼                ▼
┌──────────────────┐ ┌──────────────┐ ┌──────────────────┐
│  Catalog Service │ │ Cart Service │ │  Order Service   │
│   (Port 8001)    │ │ (Port 8002)  │ │   (Port 8003)    │
├──────────────────┤ ├──────────────┤ ├──────────────────┤
│ FastAPI + SQLite │ │ FastAPI +    │ │ FastAPI + SQLite │
│                  │ │ In-Memory    │ │                  │
│ - Product CRUD   │ │ - Cart Mgmt  │ │ - Order CRUD     │
│ - Inventory      │ │ - Checkout   │ │ - Order Tracking │
│ - Stock Reserve  │ │ - Cart Items │ │ - Status Updates │
└──────────────────┘ └──────────────┘ └──────────────────┘
        │                                      │
        │                                      ▼
        │                            ┌──────────────────┐
        │                            │ Payment Service  │
        │                            │   (Port 8004)    │
        │                            ├──────────────────┤
        │                            │ FastAPI +        │
        │                            │ In-Memory        │
        │                            │ - Process Payment│
        │                            │ - Refunds        │
        │                            │ - Payment Status │
        │                            └──────────────────┘
        │
        └────────────────────────────────────────────────┐
                                                         │
                    ┌────────────────────────────────────┘
                    │
                    ▼
        ┌──────────────────────────────────┐
        │  Kubernetes Cluster (KinD)       │
        │  ┌────────────────────────────┐  │
        │  │  ecommerce Namespace       │  │
        │  │  - Deployments (2 replicas)│  │
        │  │  - Services (ClusterIP)    │  │
        │  │  - ConfigMaps              │  │
        │  │  - Volumes                 │  │
        │  └────────────────────────────┘  │
        │  ┌────────────────────────────┐  │
        │  │  argocd Namespace          │  │
        │  │  - ArgoCD Server           │  │
        │  │  - ArgoCD Repo Server      │  │
        │  │  - ArgoCD Controller       │  │
        │  └────────────────────────────┘  │
        └──────────────────────────────────┘
```

## Service Architecture

### Catalog Service

**Purpose:** Manages product catalog, inventory, and stock availability.

**Technology Stack:**
- Framework: FastAPI (Python)
- Database: SQLite
- Port: 8001

**Key Responsibilities:**
- Product CRUD operations (Create, Read, Update, Delete)
- Inventory management
- Stock availability checking
- Stock reservation for orders
- Product categorization and filtering

**Data Model:**
```
Products Table:
- id (INTEGER, Primary Key)
- name (TEXT, Required)
- description (TEXT)
- price (REAL, Required)
- stock (INTEGER, Default: 0)
- category (TEXT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

**API Endpoints:**
- `GET /products` - List products with pagination
- `GET /products/{id}` - Get product details
- `POST /products` - Create new product
- `PUT /products/{id}` - Update product
- `DELETE /products/{id}` - Delete product
- `POST /products/{id}/reserve` - Reserve stock

### Cart Service

**Purpose:** Manages user shopping carts and cart operations.

**Technology Stack:**
- Framework: FastAPI (Python)
- Database: In-Memory (Dictionary-based)
- Port: 8002

**Key Responsibilities:**
- Shopping cart creation and management
- Add/remove items from cart
- Update item quantities
- Cart checkout preparation
- Cart summary calculations

**Data Model:**
```
Carts (In-Memory):
{
  "user_id": {
    "items": [
      {
        "product_id": int,
        "quantity": int,
        "price": float
      }
    ],
    "created_at": timestamp,
    "updated_at": timestamp
  }
}
```

**API Endpoints:**
- `GET /carts/{user_id}` - Get user's cart
- `POST /carts/{user_id}/items` - Add item to cart
- `PUT /carts/{user_id}/items/{product_id}` - Update item quantity
- `DELETE /carts/{user_id}/items/{product_id}` - Remove item
- `POST /carts/{user_id}/checkout` - Checkout cart
- `GET /carts/{user_id}/summary` - Get cart summary

### Order Service

**Purpose:** Manages order creation, tracking, and status updates.

**Technology Stack:**
- Framework: FastAPI (Python)
- Database: SQLite
- Port: 8003

**Key Responsibilities:**
- Order creation from cart items
- Order status tracking
- Order history retrieval
- Order cancellation
- Order filtering and pagination

**Data Model:**
```
Orders Table:
- id (INTEGER, Primary Key)
- user_id (TEXT, Required)
- items (TEXT, JSON-serialized)
- total_price (REAL, Required)
- status (TEXT, Default: 'pending')
- shipping_address (TEXT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

**Order Status Flow:**
```
pending → confirmed → processing → shipped → delivered
                ↓
            cancelled
```

**API Endpoints:**
- `POST /orders` - Create new order
- `GET /orders/{id}` - Get order details
- `GET /orders` - List orders with filtering
- `GET /orders/user/{user_id}` - Get user's orders
- `PUT /orders/{id}/status` - Update order status
- `DELETE /orders/{id}` - Cancel order

### Payment Service

**Purpose:** Handles payment processing and transaction management.

**Technology Stack:**
- Framework: FastAPI (Python)
- Database: In-Memory (Dictionary-based)
- Port: 8004

**Key Responsibilities:**
- Payment processing (simulated)
- Payment status tracking
- Payment refunds
- Transaction history
- Payment method handling

**Data Model:**
```
Payments (In-Memory):
{
  "payment_id": {
    "order_id": int,
    "user_id": str,
    "amount": float,
    "status": str,
    "method": str,
    "card_last_four": str,
    "created_at": timestamp,
    "updated_at": timestamp
  }
}
```

**Payment Status Flow:**
```
pending → processing → completed
              ↓
            failed

completed → refunded
```

**API Endpoints:**
- `POST /payments` - Process payment
- `GET /payments/{id}` - Get payment details
- `GET /payments` - List payments with filtering
- `GET /payments/order/{order_id}` - Get order payment
- `PUT /payments/{id}/status` - Update payment status
- `POST /payments/{id}/refund` - Refund payment

### Dashboard Service

**Purpose:** Provides real-time monitoring and analytics interface.

**Technology Stack:**
- Framework: Express.js (Node.js)
- Frontend: EJS Templates + HTML/CSS/JavaScript
- Port: 3000

**Key Responsibilities:**
- Real-time order monitoring
- Service health status display
- Dashboard statistics and metrics
- Order filtering and search
- Payment tracking visualization

**Features:**
- Auto-refresh every 10 seconds
- Service health indicators
- Order status badges
- Revenue tracking
- Responsive design for mobile/desktop

## Data Flow

### Complete Order Flow

```
1. User browses products
   └─> GET /products (Catalog Service)

2. User adds items to cart
   └─> POST /carts/{user_id}/items (Cart Service)

3. User proceeds to checkout
   └─> POST /carts/{user_id}/checkout (Cart Service)

4. System creates order
   └─> POST /orders (Order Service)
       └─> POST /products/{id}/reserve (Catalog Service)

5. System processes payment
   └─> POST /payments (Payment Service)

6. System updates order status
   └─> PUT /orders/{id}/status (Order Service)

7. Dashboard displays order
   └─> GET /api/orders (Dashboard)
       └─> GET /orders (Order Service)
```

## Kubernetes Architecture

### Deployment Strategy

Each microservice is deployed as a Kubernetes Deployment with:

**Replicas:** 2 instances for high availability (Dashboard: 1 instance)

**Resource Management:**
- Memory Request: 128MB
- Memory Limit: 256MB
- CPU Request: 100m
- CPU Limit: 500m

**Health Checks:**
- Liveness Probe: Checks every 10 seconds
- Readiness Probe: Checks every 5 seconds
- Initial Delay: 5-10 seconds

### Service Discovery

**ClusterIP Services** - Internal service discovery within the cluster
- Catalog Service: `http://catalog-service:8001`
- Cart Service: `http://cart-service:8002`
- Order Service: `http://order-service:8003`
- Payment Service: `http://payment-service:8004`
- Dashboard: `http://dashboard:3000`

**NodePort Services** - External access from the host machine
- Catalog Service: `http://localhost:30001`
- Cart Service: `http://localhost:30002`
- Order Service: `http://localhost:30003`
- Payment Service: `http://localhost:30004`
- Dashboard: `http://localhost:30005`

### Configuration Management

**ConfigMap** - Centralized configuration for all services
- Service URLs
- Database paths
- Log levels
- Environment settings

### Volume Management

**EmptyDir Volumes** - Temporary storage for SQLite databases
- Catalog Service: `/data/catalog.db`
- Order Service: `/data/orders.db`

## GitOps with ArgoCD

### ArgoCD Architecture

```
┌─────────────────────────────────────────┐
│       Git Repository                    │
│  (Kubernetes Manifests)                 │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│       ArgoCD Application                │
│  - Watches Git Repository               │
│  - Syncs Desired State                  │
│  - Monitors Application Health          │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│    Kubernetes Cluster (KinD)            │
│  - Applies Manifests                    │
│  - Runs Microservices                   │
│  - Manages Resources                    │
└─────────────────────────────────────────┘
```

### Sync Policy

**Automated Sync:** Enabled with the following settings:
- Prune: Removes resources deleted from Git
- Self-Heal: Automatically fixes drift from desired state
- Retry: Exponential backoff with 5 retries

**Revision History:** Maintains 10 previous revisions for rollback

## Scalability Considerations

### Horizontal Scaling

Services can be scaled by increasing replica counts:

```bash
kubectl scale deployment catalog-service --replicas=5 -n ecommerce
```

### Vertical Scaling

Resource limits can be increased in Kubernetes manifests:

```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "200m"
  limits:
    memory: "512Mi"
    cpu: "1000m"
```

### Load Balancing

Kubernetes automatically load-balances traffic across replicas using round-robin DNS.

## Security Architecture

### Current Implementation

- CORS enabled for cross-origin requests
- Health check endpoints for monitoring
- Resource limits to prevent resource exhaustion

### Production Recommendations

**API Gateway** - Implement API gateway for centralized security policies

**Authentication** - Add OAuth2/JWT-based authentication

**Authorization** - Implement role-based access control (RBAC)

**Encryption** - Enable TLS/HTTPS for all communications

**Network Policies** - Implement Kubernetes Network Policies for traffic control

**Secrets Management** - Use Kubernetes Secrets for sensitive data

**API Rate Limiting** - Implement rate limiting to prevent abuse

## Monitoring and Observability

### Health Checks

All services expose `/health` endpoints for Kubernetes probes:

```json
{
  "status": "healthy",
  "service": "service-name",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

### Logging

Services log to stdout, which Kubernetes captures and makes available via:

```bash
kubectl logs deployment/service-name -n ecommerce
```

### Metrics

For production, implement Prometheus metrics and Grafana dashboards for:
- Request latency
- Error rates
- Throughput
- Resource utilization

## Disaster Recovery

### Backup Strategy

**Database Backups** - Regularly backup SQLite databases:

```bash
kubectl exec deployment/catalog-service -n ecommerce -- \
  cp /data/catalog.db /backup/catalog.db
```

**Manifest Backups** - Git repository serves as version control for manifests

### Recovery Procedures

**Service Failure** - Kubernetes automatically restarts failed pods

**Data Loss** - Restore from database backups

**Cluster Failure** - Recreate cluster and redeploy using ArgoCD

## Future Enhancements

### Event-Driven Architecture

Implement Apache Kafka or RabbitMQ for asynchronous communication between services:

```
Order Service → Kafka Topic → Payment Service
             → Kafka Topic → Notification Service
```

### Service Mesh

Implement Istio for advanced traffic management:
- Circuit breaking
- Distributed tracing
- Mutual TLS
- Traffic policies

### API Gateway

Implement Kong or Nginx Ingress for:
- Request routing
- Rate limiting
- Authentication
- API versioning

### Observability Stack

Implement ELK Stack (Elasticsearch, Logstash, Kibana) for centralized logging and Prometheus/Grafana for metrics.

### Database Optimization

Replace SQLite with production-grade databases:
- PostgreSQL for relational data
- Redis for caching
- MongoDB for document storage

---

**Author:** Manus AI  
**Last Updated:** December 2024  
**Version:** 1.0.0
