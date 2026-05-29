const express      = require('express');
const cors         = require('cors');
const swaggerUi    = require('swagger-ui-express');
const swaggerSpec  = require('./config/swagger');

const app = express();

app.use(cors({ origin: '*' }));  // Flutter mobile + Render need open CORS
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Swagger UI
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
  customSiteTitle: 'Ecommerce API Docs',
  swaggerOptions: { persistAuthorization: true },
}));

// Routes
app.use('/auth',       require('./routes/auth.routes'));
app.use('/products',   require('./routes/product.routes'));
app.use('/categories', require('./routes/category.routes'));
app.use('/carts',      require('./routes/cart.routes'));
app.use('/orders',     require('./routes/order.routes'));
app.use('/users',      require('./routes/user.routes'));

// Health check
app.get('/health', (req, res) => res.json({ status: 'ok', timestamp: new Date().toISOString() }));

// 404 catch-all
app.use((req, res) => res.status(404).json({ message: `Route ${req.method} ${req.path} not found` }));

// Global error handler
app.use((err, req, res, next) => {
  console.error(err);
  res.status(err.status || 500).json({ message: err.message || 'Internal server error' });
});

module.exports = app;
