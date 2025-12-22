import express from 'express';
import axios from 'axios';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 3000;

// Service URLs
const CATALOG_SERVICE_URL = process.env.CATALOG_SERVICE_URL || 'http://localhost:8001';
const CART_SERVICE_URL = process.env.CART_SERVICE_URL || 'http://localhost:8002';
const ORDER_SERVICE_URL = process.env.ORDER_SERVICE_URL || 'http://localhost:8003';
const PAYMENT_SERVICE_URL = process.env.PAYMENT_SERVICE_URL || 'http://localhost:8004';

// Middleware
app.use(express.static('public'));
app.use(express.json());
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));

// Helper function to make API calls with error handling
async function apiCall(url, method = 'GET', data = null) {
  try {
    const config = { method, url };
    if (data) config.data = data;
    const response = await axios(config);
    return { success: true, data: response.data };
  } catch (error) {
    console.error(`API call failed: ${url}`, error.message);
    return { success: false, error: error.message };
  }
}

// Routes

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    service: 'dashboard',
    timestamp: new Date().toISOString()
  });
});

// Dashboard home page
app.get('/', async (req, res) => {
  try {
    // Fetch summary data from all services
    const [catalogHealth, orderHealth, paymentHealth] = await Promise.all([
      apiCall(`${CATALOG_SERVICE_URL}/health`),
      apiCall(`${ORDER_SERVICE_URL}/health`),
      apiCall(`${PAYMENT_SERVICE_URL}/health`)
    ]);

    const servicesStatus = {
      catalog: catalogHealth.success ? 'healthy' : 'unhealthy',
      order: orderHealth.success ? 'healthy' : 'unhealthy',
      payment: paymentHealth.success ? 'healthy' : 'unhealthy'
    };

    res.render('dashboard', { servicesStatus });
  } catch (error) {
    console.error('Error loading dashboard:', error);
    res.render('dashboard', { servicesStatus: { catalog: 'error', order: 'error', payment: 'error' } });
  }
});

// API endpoint to get all orders
app.get('/api/orders', async (req, res) => {
  const { user_id, status, skip = 0, limit = 10 } = req.query;
  
  let url = `${ORDER_SERVICE_URL}/orders?skip=${skip}&limit=${limit}`;
  if (user_id) url += `&user_id=${user_id}`;
  if (status) url += `&status=${status}`;

  const result = await apiCall(url);
  res.json(result);
});

// API endpoint to get single order
app.get('/api/orders/:orderId', async (req, res) => {
  const result = await apiCall(`${ORDER_SERVICE_URL}/orders/${req.params.orderId}`);
  res.json(result);
});

// API endpoint to get order status
app.get('/api/orders/:orderId/status', async (req, res) => {
  const result = await apiCall(`${ORDER_SERVICE_URL}/orders/${req.params.orderId}/status`);
  res.json(result);
});

// API endpoint to get user orders
app.get('/api/users/:userId/orders', async (req, res) => {
  const result = await apiCall(`${ORDER_SERVICE_URL}/orders/user/${req.params.userId}`);
  res.json(result);
});

// API endpoint to update order status
app.put('/api/orders/:orderId/status', async (req, res) => {
  const { status } = req.body;
  const result = await apiCall(
    `${ORDER_SERVICE_URL}/orders/${req.params.orderId}/status`,
    'PUT',
    { status }
  );
  res.json(result);
});

// API endpoint to get order payment
app.get('/api/orders/:orderId/payment', async (req, res) => {
  const result = await apiCall(`${PAYMENT_SERVICE_URL}/payments/order/${req.params.orderId}`);
  res.json(result);
});

// API endpoint to get all payments
app.get('/api/payments', async (req, res) => {
  const { order_id, user_id, status, skip = 0, limit = 10 } = req.query;
  
  let url = `${PAYMENT_SERVICE_URL}/payments?skip=${skip}&limit=${limit}`;
  if (order_id) url += `&order_id=${order_id}`;
  if (user_id) url += `&user_id=${user_id}`;
  if (status) url += `&status=${status}`;

  const result = await apiCall(url);
  res.json(result);
});

// API endpoint to get products
app.get('/api/products', async (req, res) => {
  const { category, skip = 0, limit = 10 } = req.query;
  
  let url = `${CATALOG_SERVICE_URL}/products?skip=${skip}&limit=${limit}`;
  if (category) url += `&category=${category}`;

  const result = await apiCall(url);
  res.json(result);
});

// API endpoint to get services status
app.get('/api/services/status', async (req, res) => {
  const [catalog, cart, order, payment] = await Promise.all([
    apiCall(`${CATALOG_SERVICE_URL}/health`),
    apiCall(`${CART_SERVICE_URL}/health`),
    apiCall(`${ORDER_SERVICE_URL}/health`),
    apiCall(`${PAYMENT_SERVICE_URL}/health`)
  ]);

  res.json({
    catalog: { status: catalog.success ? 'healthy' : 'unhealthy', url: CATALOG_SERVICE_URL },
    cart: { status: cart.success ? 'healthy' : 'unhealthy', url: CART_SERVICE_URL },
    order: { status: order.success ? 'healthy' : 'unhealthy', url: ORDER_SERVICE_URL },
    payment: { status: payment.success ? 'healthy' : 'unhealthy', url: PAYMENT_SERVICE_URL }
  });
});

// API endpoint to get dashboard stats
app.get('/api/stats', async (req, res) => {
  try {
    const ordersResult = await apiCall(`${ORDER_SERVICE_URL}/orders?limit=1000`);
    const paymentsResult = await apiCall(`${PAYMENT_SERVICE_URL}/payments?limit=1000`);

    let stats = {
      totalOrders: 0,
      pendingOrders: 0,
      completedOrders: 0,
      totalRevenue: 0,
      completedPayments: 0,
      failedPayments: 0
    };

    if (ordersResult.success && Array.isArray(ordersResult.data)) {
      stats.totalOrders = ordersResult.data.length;
      stats.pendingOrders = ordersResult.data.filter(o => o.status === 'pending').length;
      stats.completedOrders = ordersResult.data.filter(o => o.status === 'delivered').length;
      stats.totalRevenue = ordersResult.data.reduce((sum, o) => sum + (o.total_price || 0), 0);
    }

    if (paymentsResult.success && Array.isArray(paymentsResult.data)) {
      stats.completedPayments = paymentsResult.data.filter(p => p.status === 'completed').length;
      stats.failedPayments = paymentsResult.data.filter(p => p.status === 'failed').length;
    }

    res.json(stats);
  } catch (error) {
    console.error('Error fetching stats:', error);
    res.status(500).json({ error: 'Failed to fetch stats' });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`Dashboard server running on http://0.0.0.0:${PORT}`);
  console.log(`Catalog Service: ${CATALOG_SERVICE_URL}`);
  console.log(`Cart Service: ${CART_SERVICE_URL}`);
  console.log(`Order Service: ${ORDER_SERVICE_URL}`);
  console.log(`Payment Service: ${PAYMENT_SERVICE_URL}`);
});
