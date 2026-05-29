const router = require('express').Router();
const ctrl   = require('../controllers/user.controller');
const { auth, adminOnly } = require('../middleware/auth');

/**
 * @swagger
 * tags:
 *   name: Users
 *   description: User management (admin) and dashboard stats
 */

/**
 * @swagger
 * /users/dashboard/stats:
 *   get:
 *     summary: Admin dashboard statistics
 *     tags: [Users]
 *     responses:
 *       200:
 *         description: Counts and recent orders
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 totalUsers:    { type: integer }
 *                 totalProducts: { type: integer }
 *                 totalOrders:   { type: integer }
 *                 totalRevenue:  { type: number }
 *                 recentOrders:  { type: array }
 */
router.get('/dashboard/stats', auth, adminOnly, ctrl.getDashboardStats);

/**
 * @swagger
 * /users:
 *   get:
 *     summary: List all users (admin only)
 *     tags: [Users]
 *     parameters:
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 30 }
 *       - in: query
 *         name: skip
 *         schema: { type: integer, default: 0 }
 *     responses:
 *       200:
 *         description: Paginated user list
 */
router.get('/', auth, adminOnly, ctrl.getAll);

/**
 * @swagger
 * /users/{id}:
 *   get:
 *     summary: Get a user by ID
 *     tags: [Users]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: User profile
 *       404:
 *         description: Not found
 */
router.get('/:id', auth, ctrl.getById);

/**
 * @swagger
 * /users/{id}:
 *   put:
 *     summary: Update a user (admin only)
 *     tags: [Users]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               firstName: { type: string }
 *               lastName:  { type: string }
 *               role:      { type: string, enum: [user, admin] }
 *     responses:
 *       200:
 *         description: Updated user
 */
router.put('/:id', auth, adminOnly, ctrl.update);

/**
 * @swagger
 * /users/{id}:
 *   delete:
 *     summary: Delete a user (admin only)
 *     tags: [Users]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Deleted
 */
router.delete('/:id', auth, adminOnly, ctrl.remove);

module.exports = router;
