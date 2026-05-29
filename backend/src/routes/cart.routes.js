const router = require('express').Router();
const ctrl   = require('../controllers/cart.controller');
const { auth } = require('../middleware/auth');

/**
 * @swagger
 * tags:
 *   name: Cart
 *   description: Shopping cart operations
 */

/**
 * @swagger
 * /carts/user/{userId}:
 *   get:
 *     summary: Get a user's cart
 *     tags: [Cart]
 *     parameters:
 *       - in: path
 *         name: userId
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Cart with items
 */
router.get('/user/:userId', auth, ctrl.getUserCart);

/**
 * @swagger
 * /carts/add:
 *   post:
 *     summary: Add/update items in a cart
 *     tags: [Cart]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [userId, products]
 *             properties:
 *               userId:
 *                 type: string
 *               products:
 *                 type: array
 *                 items:
 *                   type: object
 *                   properties:
 *                     id:       { type: string }
 *                     quantity: { type: integer, minimum: 1 }
 *     responses:
 *       200:
 *         description: Updated cart
 */
router.post('/add', auth, ctrl.addToCart);

module.exports = router;
