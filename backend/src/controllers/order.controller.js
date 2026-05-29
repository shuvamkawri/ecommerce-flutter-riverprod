const Order   = require('../models/Order');
const Cart    = require('../models/Cart');
const Product = require('../models/Product');

exports.getAll = async (req, res) => {
  try {
    const limit = Math.min(parseInt(req.query.limit) || 30, 100);
    const skip  = parseInt(req.query.skip)  || 0;
    const filter = req.query.status ? { status: req.query.status } : {};
    const [orders, total] = await Promise.all([
      Order.find(filter).sort({ createdAt: -1 }).skip(skip).limit(limit)
        .populate('userId', 'firstName lastName email numId'),
      Order.countDocuments(filter),
    ]);
    res.json({ orders, total, skip, limit });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getById = async (req, res) => {
  try {
    const order = await Order.findById(req.params.id).populate('userId', 'firstName lastName email numId');
    if (!order) return res.status(404).json({ message: 'Order not found' });
    res.json(order);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.placeOrder = async (req, res) => {
  try {
    const userId = req.user._id;
    const { shippingAddress, paymentMethod } = req.body;

    const cart = await Cart.findOne({ userId }).populate('items.productId');
    if (!cart || cart.items.length === 0) {
      return res.status(400).json({ message: 'Cart is empty' });
    }

    const items = cart.items.map(i => ({
      productId: i.productId._id,
      title:     i.productId.title,
      price:     i.price,
      quantity:  i.quantity,
      thumbnail: i.productId.thumbnail,
    }));
    const total = items.reduce((s, i) => s + i.price * i.quantity, 0);

    const order = await Order.create({
      userId, items, total,
      shippingAddress: shippingAddress || {},
      paymentMethod: paymentMethod || 'COD',
    });

    // Deduct stock and clear cart in parallel
    await Promise.all([
      ...cart.items.map(i =>
        Product.findByIdAndUpdate(i.productId._id, { $inc: { stock: -i.quantity } })
      ),
      Cart.findOneAndUpdate({ userId }, { items: [] }),
    ]);

    res.status(201).json(order);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

exports.updateStatus = async (req, res) => {
  try {
    const order = await Order.findByIdAndUpdate(req.params.id, { status: req.body.status }, { new: true, runValidators: true });
    if (!order) return res.status(404).json({ message: 'Order not found' });
    res.json(order);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

exports.getUserOrders = async (req, res) => {
  try {
    const orders = await Order.find({ userId: req.params.userId }).sort({ createdAt: -1 });
    res.json({ orders, total: orders.length });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
