const router = require('express').Router();
const ctrl   = require('../controllers/order.controller');
const { auth, adminOnly } = require('../middleware/auth');

/**
 * @swagger
 * tags:
 *   name: Orders
 *   description: Order placement and management
 */

/**
 * @swagger
 * /orders:
 *   get:
 *     summary: List all orders (admin only)
 *     tags: [Orders]
 *     parameters:
 *       - in: query
 *         name: status
 *         schema: { type: string, enum: [pending, processing, shipped, delivered, cancelled] }
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 30 }
 *       - in: query
 *         name: skip
 *         schema: { type: integer, default: 0 }
 *     responses:
 *       200:
 *         description: Paginated orders
 */
router.get('/', auth, adminOnly, ctrl.getAll);

/**
 * @swagger
 * /orders/place:
 *   post:
 *     summary: Place an order from the current user's cart
 *     tags: [Orders]
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               shippingAddress:
 *                 type: object
 *                 properties:
 *                   street:  { type: string }
 *                   city:    { type: string }
 *                   state:   { type: string }
 *                   zip:     { type: string }
 *                   country: { type: string }
 *               paymentMethod: { type: string, example: COD }
 *     responses:
 *       201:
 *         description: Order placed
 *       400:
 *         description: Cart is empty
 */
router.post('/place', auth, ctrl.placeOrder);

/**
 * @swagger
 * /orders/{id}:
 *   get:
 *     summary: Get an order by ID
 *     tags: [Orders]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Order detail
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Order' }
 *       404:
 *         description: Not found
 */
router.get('/:id', auth, ctrl.getById);

/**
 * @swagger
 * /orders/{id}/status:
 *   patch:
 *     summary: Update order status (admin only)
 *     tags: [Orders]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [status]
 *             properties:
 *               status: { type: string, enum: [pending, processing, shipped, delivered, cancelled] }
 *     responses:
 *       200:
 *         description: Updated order
 */
router.patch('/:id/status', auth, adminOnly, ctrl.updateStatus);

module.exports = router;
