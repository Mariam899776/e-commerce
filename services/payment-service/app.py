"""
Payment Service - Microservice for payment processing
Provides REST API for payment confirmation and processing (fake payments)
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional, Dict
from datetime import datetime
from enum import Enum
import uuid

app = FastAPI(
    title="Payment Service",
    description="Microservice for processing payments",
    version="1.0.0"
)

# CORS middleware for cross-service communication
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# In-memory database for payments
# Structure: {payment_id: {order_id, user_id, amount, status, method, created_at, updated_at}}
payments: Dict[str, dict] = {}

# Enums
class PaymentStatus(str, Enum):
    PENDING = "pending"
    PROCESSING = "processing"
    COMPLETED = "completed"
    FAILED = "failed"
    REFUNDED = "refunded"

class PaymentMethod(str, Enum):
    CREDIT_CARD = "credit_card"
    DEBIT_CARD = "debit_card"
    PAYPAL = "paypal"
    BANK_TRANSFER = "bank_transfer"

# Pydantic models
class ProcessPaymentRequest(BaseModel):
    order_id: int
    user_id: str
    amount: float
    method: PaymentMethod
    card_last_four: Optional[str] = None

class Payment(BaseModel):
    payment_id: str
    order_id: int
    user_id: str
    amount: float
    status: str
    method: str
    card_last_four: Optional[str] = None
    created_at: str
    updated_at: str

class PaymentStatusUpdate(BaseModel):
    status: PaymentStatus

# Helper functions
def generate_payment_id():
    """Generate a unique payment ID"""
    return str(uuid.uuid4())

# API Endpoints

@app.get("/health")
def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "payment-service",
        "timestamp": datetime.utcnow().isoformat()
    }

@app.post("/payments", response_model=Payment)
def process_payment(payment_request: ProcessPaymentRequest):
    """Process a payment for an order"""
    payment_id = generate_payment_id()
    
    # Simulate payment processing - in real world, integrate with payment gateway
    # For demo, randomly succeed or fail (90% success rate)
    import random
    success = random.random() < 0.9
    
    payment = {
        "payment_id": payment_id,
        "order_id": payment_request.order_id,
        "user_id": payment_request.user_id,
        "amount": payment_request.amount,
        "status": PaymentStatus.COMPLETED.value if success else PaymentStatus.FAILED.value,
        "method": payment_request.method.value,
        "card_last_four": payment_request.card_last_four,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    payments[payment_id] = payment
    
    return payment

@app.get("/payments/{payment_id}", response_model=Payment)
def get_payment(payment_id: str):
    """Get a specific payment by ID"""
    if payment_id not in payments:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    return payments[payment_id]

@app.get("/payments", response_model=List[Payment])
def list_payments(
    order_id: Optional[int] = Query(None),
    user_id: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=100)
):
    """
    List payments with optional filtering
    
    Query parameters:
    - order_id: Filter by order ID
    - user_id: Filter by user ID
    - status: Filter by payment status
    - skip: Number of payments to skip (pagination)
    - limit: Number of payments to return (pagination)
    """
    filtered_payments = list(payments.values())
    
    if order_id:
        filtered_payments = [p for p in filtered_payments if p["order_id"] == order_id]
    
    if user_id:
        filtered_payments = [p for p in filtered_payments if p["user_id"] == user_id]
    
    if status:
        filtered_payments = [p for p in filtered_payments if p["status"] == status]
    
    # Sort by creation time (newest first)
    filtered_payments.sort(key=lambda x: x["created_at"], reverse=True)
    
    # Apply pagination
    return filtered_payments[skip:skip + limit]

@app.put("/payments/{payment_id}/status", response_model=Payment)
def update_payment_status(payment_id: str, status_update: PaymentStatusUpdate):
    """Update the status of a payment"""
    if payment_id not in payments:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    payment = payments[payment_id]
    payment["status"] = status_update.status.value
    payment["updated_at"] = datetime.utcnow().isoformat()
    
    return payment

@app.post("/payments/{payment_id}/refund", response_model=Payment)
def refund_payment(payment_id: str):
    """Refund a payment"""
    if payment_id not in payments:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    payment = payments[payment_id]
    
    if payment["status"] != PaymentStatus.COMPLETED.value:
        raise HTTPException(status_code=400, detail="Can only refund completed payments")
    
    payment["status"] = PaymentStatus.REFUNDED.value
    payment["updated_at"] = datetime.utcnow().isoformat()
    
    return payment

@app.get("/payments/order/{order_id}")
def get_order_payment(order_id: int):
    """Get payment information for a specific order"""
    order_payments = [p for p in payments.values() if p["order_id"] == order_id]
    
    if not order_payments:
        raise HTTPException(status_code=404, detail="No payment found for this order")
    
    # Return the most recent payment for the order
    return max(order_payments, key=lambda x: x["created_at"])

@app.get("/payments/user/{user_id}")
def get_user_payments(user_id: str):
    """Get all payments for a specific user"""
    user_payments = [p for p in payments.values() if p["user_id"] == user_id]
    
    # Sort by creation time (newest first)
    user_payments.sort(key=lambda x: x["created_at"], reverse=True)
    
    return user_payments

@app.get("/payments/{payment_id}/status")
def get_payment_status(payment_id: str):
    """Get the status of a payment"""
    if payment_id not in payments:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    payment = payments[payment_id]
    
    return {
        "payment_id": payment_id,
        "order_id": payment["order_id"],
        "status": payment["status"],
        "updated_at": payment["updated_at"]
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8004)
