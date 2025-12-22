# E-Commerce Microservices - API Documentation

Complete API reference for all microservices in the e-commerce platform.

## Catalog Service API

### Base URL
```
http://localhost:30001
```

### Endpoints

#### Health Check
```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "catalog-service",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### List Products
```http
GET /products?category=Electronics&skip=0&limit=10
```

**Query Parameters:**
- `category` (optional) - Filter by product category
- `skip` (optional, default: 0) - Number of products to skip
- `limit` (optional, default: 10, max: 100) - Number of products to return

**Response:**
```json
[
  {
    "id": 1,
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 999.99,
    "stock": 10,
    "category": "Electronics",
    "created_at": "2024-01-15T10:00:00.000Z",
    "updated_at": "2024-01-15T10:00:00.000Z"
  }
]
```

#### Get Product
```http
GET /products/{product_id}
```

**Path Parameters:**
- `product_id` (required) - Product ID

**Response:**
```json
{
  "id": 1,
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 999.99,
  "stock": 10,
  "category": "Electronics",
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:00:00.000Z"
}
```

#### Create Product
```http
POST /products
Content-Type: application/json

{
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 999.99,
  "stock": 10,
  "category": "Electronics"
}
```

**Response:** (201 Created)
```json
{
  "id": 1,
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 999.99,
  "stock": 10,
  "category": "Electronics",
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:00:00.000Z"
}
```

#### Update Product
```http
PUT /products/{product_id}
Content-Type: application/json

{
  "name": "Updated Laptop",
  "price": 899.99,
  "stock": 15
}
```

**Response:**
```json
{
  "id": 1,
  "name": "Updated Laptop",
  "description": "High-performance laptop",
  "price": 899.99,
  "stock": 15,
  "category": "Electronics",
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Delete Product
```http
DELETE /products/{product_id}
```

**Response:**
```json
{
  "message": "Product deleted successfully",
  "product_id": 1
}
```

#### Check Stock
```http
GET /products/{product_id}/stock
```

**Response:**
```json
{
  "product_id": 1,
  "name": "Laptop",
  "stock": 10,
  "available": true
}
```

#### Reserve Stock
```http
POST /products/{product_id}/reserve?quantity=2
```

**Query Parameters:**
- `quantity` (optional, default: 1) - Quantity to reserve

**Response:**
```json
{
  "product_id": 1,
  "reserved_quantity": 2,
  "remaining_stock": 8
}
```

---

## Cart Service API

### Base URL
```
http://localhost:30002
```

### Endpoints

#### Health Check
```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "cart-service",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Get Cart
```http
GET /carts/{user_id}
```

**Path Parameters:**
- `user_id` (required) - User identifier

**Response:**
```json
{
  "user_id": "user123",
  "items": [
    {
      "product_id": 1,
      "quantity": 2,
      "price": 999.99
    }
  ],
  "total_price": 1999.98,
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:15:00.000Z"
}
```

#### Add Item to Cart
```http
POST /carts/{user_id}/items
Content-Type: application/json

{
  "product_id": 1,
  "quantity": 2,
  "price": 999.99
}
```

**Response:**
```json
{
  "user_id": "user123",
  "items": [
    {
      "product_id": 1,
      "quantity": 2,
      "price": 999.99
    }
  ],
  "total_price": 1999.98,
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:15:00.000Z"
}
```

#### Update Cart Item
```http
PUT /carts/{user_id}/items/{product_id}
Content-Type: application/json

{
  "quantity": 3
}
```

**Response:**
```json
{
  "user_id": "user123",
  "items": [
    {
      "product_id": 1,
      "quantity": 3,
      "price": 999.99
    }
  ],
  "total_price": 2999.97,
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:20:00.000Z"
}
```

#### Remove Item from Cart
```http
DELETE /carts/{user_id}/items/{product_id}
```

**Response:**
```json
{
  "user_id": "user123",
  "items": [],
  "total_price": 0,
  "created_at": "2024-01-15T10:00:00.000Z",
  "updated_at": "2024-01-15T10:25:00.000Z"
}
```

#### Clear Cart
```http
DELETE /carts/{user_id}
```

**Response:**
```json
{
  "message": "Cart cleared successfully",
  "user_id": "user123"
}
```

#### Checkout Cart
```http
POST /carts/{user_id}/checkout
```

**Response:**
```json
{
  "user_id": "user123",
  "items": [
    {
      "product_id": 1,
      "quantity": 2,
      "price": 999.99
    }
  ],
  "total_price": 1999.98,
  "checkout_time": "2024-01-15T10:30:00.000Z"
}
```

#### Get Cart Summary
```http
GET /carts/{user_id}/summary
```

**Response:**
```json
{
  "user_id": "user123",
  "item_count": 2,
  "total_price": 1999.98,
  "items": [
    {
      "product_id": 1,
      "quantity": 2,
      "price": 999.99
    }
  ]
}
```

---

## Order Service API

### Base URL
```
http://localhost:30003
```

### Endpoints

#### Health Check
```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "order-service",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Create Order
```http
POST /orders
Content-Type: application/json

{
  "user_id": "user123",
  "items": [
    {
      "product_id": 1,
      "quantity": 2,
      "price": 999.99
    }
  ],
  "total_price": 1999.98,
  "shipping_address": "123 Main St, City, State 12345"
}
```

**Response:** (201 Created)
```json
{
  "id": 1,
  "user_id": "user123",
  "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
  "total_price": 1999.98,
  "status": "pending",
  "shipping_address": "123 Main St, City, State 12345",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Get Order
```http
GET /orders/{order_id}
```

**Path Parameters:**
- `order_id` (required) - Order ID

**Response:**
```json
{
  "id": 1,
  "user_id": "user123",
  "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
  "total_price": 1999.98,
  "status": "pending",
  "shipping_address": "123 Main St, City, State 12345",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### List Orders
```http
GET /orders?user_id=user123&status=pending&skip=0&limit=10
```

**Query Parameters:**
- `user_id` (optional) - Filter by user ID
- `status` (optional) - Filter by status (pending, confirmed, processing, shipped, delivered, cancelled)
- `skip` (optional, default: 0) - Number of orders to skip
- `limit` (optional, default: 10, max: 100) - Number of orders to return

**Response:**
```json
[
  {
    "id": 1,
    "user_id": "user123",
    "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
    "total_price": 1999.98,
    "status": "pending",
    "shipping_address": "123 Main St, City, State 12345",
    "created_at": "2024-01-15T10:30:00.000Z",
    "updated_at": "2024-01-15T10:30:00.000Z"
  }
]
```

#### Get User Orders
```http
GET /orders/user/{user_id}
```

**Path Parameters:**
- `user_id` (required) - User identifier

**Response:**
```json
[
  {
    "id": 1,
    "user_id": "user123",
    "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
    "total_price": 1999.98,
    "status": "pending",
    "shipping_address": "123 Main St, City, State 12345",
    "created_at": "2024-01-15T10:30:00.000Z",
    "updated_at": "2024-01-15T10:30:00.000Z"
  }
]
```

#### Get Order Status
```http
GET /orders/{order_id}/status
```

**Response:**
```json
{
  "order_id": 1,
  "status": "pending",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Update Order Status
```http
PUT /orders/{order_id}/status
Content-Type: application/json

{
  "status": "confirmed"
}
```

**Valid Status Values:** pending, confirmed, processing, shipped, delivered, cancelled

**Response:**
```json
{
  "id": 1,
  "user_id": "user123",
  "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
  "total_price": 1999.98,
  "status": "confirmed",
  "shipping_address": "123 Main St, City, State 12345",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:35:00.000Z"
}
```

#### Cancel Order
```http
DELETE /orders/{order_id}
```

**Response:**
```json
{
  "message": "Order cancelled successfully",
  "order": {
    "id": 1,
    "user_id": "user123",
    "items": "[{\"product_id\": 1, \"quantity\": 2, \"price\": 999.99}]",
    "total_price": 1999.98,
    "status": "cancelled",
    "shipping_address": "123 Main St, City, State 12345",
    "created_at": "2024-01-15T10:30:00.000Z",
    "updated_at": "2024-01-15T10:40:00.000Z"
  }
}
```

---

## Payment Service API

### Base URL
```
http://localhost:30004
```

### Endpoints

#### Health Check
```http
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "payment-service",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

#### Process Payment
```http
POST /payments
Content-Type: application/json

{
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "method": "credit_card",
  "card_last_four": "4242"
}
```

**Payment Methods:** credit_card, debit_card, paypal, bank_transfer

**Response:** (201 Created)
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "status": "completed",
  "method": "credit_card",
  "card_last_four": "4242",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Get Payment
```http
GET /payments/{payment_id}
```

**Path Parameters:**
- `payment_id` (required) - Payment ID (UUID)

**Response:**
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "status": "completed",
  "method": "credit_card",
  "card_last_four": "4242",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### List Payments
```http
GET /payments?order_id=1&user_id=user123&status=completed&skip=0&limit=10
```

**Query Parameters:**
- `order_id` (optional) - Filter by order ID
- `user_id` (optional) - Filter by user ID
- `status` (optional) - Filter by status (pending, processing, completed, failed, refunded)
- `skip` (optional, default: 0) - Number of payments to skip
- `limit` (optional, default: 10, max: 100) - Number of payments to return

**Response:**
```json
[
  {
    "payment_id": "550e8400-e29b-41d4-a716-446655440000",
    "order_id": 1,
    "user_id": "user123",
    "amount": 1999.98,
    "status": "completed",
    "method": "credit_card",
    "card_last_four": "4242",
    "created_at": "2024-01-15T10:30:00.000Z",
    "updated_at": "2024-01-15T10:30:00.000Z"
  }
]
```

#### Get Order Payment
```http
GET /payments/order/{order_id}
```

**Path Parameters:**
- `order_id` (required) - Order ID

**Response:**
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "status": "completed",
  "method": "credit_card",
  "card_last_four": "4242",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Get User Payments
```http
GET /payments/user/{user_id}
```

**Path Parameters:**
- `user_id` (required) - User identifier

**Response:**
```json
[
  {
    "payment_id": "550e8400-e29b-41d4-a716-446655440000",
    "order_id": 1,
    "user_id": "user123",
    "amount": 1999.98,
    "status": "completed",
    "method": "credit_card",
    "card_last_four": "4242",
    "created_at": "2024-01-15T10:30:00.000Z",
    "updated_at": "2024-01-15T10:30:00.000Z"
  }
]
```

#### Get Payment Status
```http
GET /payments/{payment_id}/status
```

**Response:**
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "status": "completed",
  "updated_at": "2024-01-15T10:30:00.000Z"
}
```

#### Update Payment Status
```http
PUT /payments/{payment_id}/status
Content-Type: application/json

{
  "status": "completed"
}
```

**Valid Status Values:** pending, processing, completed, failed, refunded

**Response:**
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "status": "completed",
  "method": "credit_card",
  "card_last_four": "4242",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:35:00.000Z"
}
```

#### Refund Payment
```http
POST /payments/{payment_id}/refund
```

**Response:**
```json
{
  "payment_id": "550e8400-e29b-41d4-a716-446655440000",
  "order_id": 1,
  "user_id": "user123",
  "amount": 1999.98,
  "status": "refunded",
  "method": "credit_card",
  "card_last_four": "4242",
  "created_at": "2024-01-15T10:30:00.000Z",
  "updated_at": "2024-01-15T10:45:00.000Z"
}
```

---

## Common Response Codes

| Code | Meaning | Description |
|------|---------|-------------|
| 200 | OK | Request succeeded |
| 201 | Created | Resource created successfully |
| 400 | Bad Request | Invalid request parameters |
| 404 | Not Found | Resource not found |
| 500 | Internal Server Error | Server error |

## Error Response Format

All services return errors in the following format:

```json
{
  "detail": "Error message describing what went wrong"
}
```

## Rate Limiting

Currently, there are no rate limits implemented. For production, implement rate limiting to prevent abuse.

## Authentication

Currently, all endpoints are public. For production, implement authentication and authorization mechanisms.

---

**Last Updated:** December 2024  
**Version:** 1.0.0
