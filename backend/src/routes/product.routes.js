const router = require('express').Router();
const ctrl   = require('../controllers/product.controller');
const { auth, adminOnly } = require('../middleware/auth');

/**
 * @swagger
 * tags:
 *   name: Products
 *   description: Product catalogue — public reads, admin writes
 */

/**
 * @swagger
 * /products:
 *   get:
 *     summary: List all products (paginated)
 *     tags: [Products]
 *     security: []
 *     parameters:
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 30 }
 *       - in: query
 *         name: skip
 *         schema: { type: integer, default: 0 }
 *       - in: query
 *         name: sortBy
 *         schema: { type: string, example: price }
 *       - in: query
 *         name: order
 *         schema: { type: string, enum: [asc, desc], default: desc }
 *     responses:
 *       200:
 *         description: Paginated product list
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 products: { type: array, items: { $ref: '#/components/schemas/Product' } }
 *                 total:    { type: integer }
 *                 skip:     { type: integer }
 *                 limit:    { type: integer }
 */
router.get('/', ctrl.getAll);

/**
 * @swagger
 * /products/search:
 *   get:
 *     summary: Search products by title, description, or brand
 *     tags: [Products]
 *     security: []
 *     parameters:
 *       - in: query
 *         name: q
 *         required: true
 *         schema: { type: string, example: iPhone }
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 30 }
 *       - in: query
 *         name: skip
 *         schema: { type: integer, default: 0 }
 *     responses:
 *       200:
 *         description: Search results
 */
router.get('/search', ctrl.search);

/**
 * @swagger
 * /products/categories:
 *   get:
 *     summary: Get list of distinct categories
 *     tags: [Products]
 *     security: []
 *     responses:
 *       200:
 *         description: Array of category names
 *         content:
 *           application/json:
 *             schema: { type: array, items: { type: string } }
 */
router.get('/categories', ctrl.getCategories);

/**
 * @swagger
 * /products/category/{category}:
 *   get:
 *     summary: Get products by category
 *     tags: [Products]
 *     security: []
 *     parameters:
 *       - in: path
 *         name: category
 *         required: true
 *         schema: { type: string, example: smartphones }
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 30 }
 *       - in: query
 *         name: skip
 *         schema: { type: integer, default: 0 }
 *     responses:
 *       200:
 *         description: Products in the given category
 */
router.get('/category/:category', ctrl.getByCategory);

/**
 * @swagger
 * /products/{id}:
 *   get:
 *     summary: Get a single product by ID
 *     tags: [Products]
 *     security: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Product detail
 *         content:
 *           application/json:
 *             schema: { $ref: '#/components/schemas/Product' }
 *       404:
 *         description: Not found
 */
router.get('/:id', ctrl.getById);

/**
 * @swagger
 * /products:
 *   post:
 *     summary: Create a product (admin only)
 *     tags: [Products]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema: { $ref: '#/components/schemas/ProductInput' }
 *     responses:
 *       201:
 *         description: Created product
 *       403:
 *         description: Admin access required
 */
router.post('/', auth, adminOnly, ctrl.create);

/**
 * @swagger
 * /products/{id}:
 *   put:
 *     summary: Update a product (admin only)
 *     tags: [Products]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     requestBody:
 *       content:
 *         application/json:
 *           schema: { $ref: '#/components/schemas/ProductInput' }
 *     responses:
 *       200:
 *         description: Updated product
 *       404:
 *         description: Not found
 */
router.put('/:id', auth, adminOnly, ctrl.update);

/**
 * @swagger
 * /products/{id}:
 *   delete:
 *     summary: Delete a product (admin only)
 *     tags: [Products]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200:
 *         description: Deleted
 *       404:
 *         description: Not found
 */
router.delete('/:id', auth, adminOnly, ctrl.remove);

module.exports = router;
