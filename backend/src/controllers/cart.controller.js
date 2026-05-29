const Cart    = require('../models/Cart');
const Product = require('../models/Product');
const User    = require('../models/User');

// Resolve either an integer numId or a MongoDB ObjectID to User._id
async function resolveUserId(raw) {
  const numId = parseInt(raw);
  if (!isNaN(numId)) {
    const user = await User.findOne({ numId });
    return user?._id;
  }
  return raw;
}

exports.getUserCart = async (req, res) => {
  try {
    const userId = await resolveUserId(req.params.userId);
    if (!userId) return res.status(404).json({ message: 'User not found' });

    const cart = await Cart.findOne({ userId }).populate('items.productId');
    if (!cart) return res.json({ userId: req.params.userId, items: [], total: 0 });

    const items = cart.items.map(item => ({
      product:  item.productId,
      quantity: item.quantity,
      price:    item.price,
    }));
    res.json({ id: cart._id, userId: req.params.userId, items, total: cart.total });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.addToCart = async (req, res) => {
  try {
    const { userId, products } = req.body;
    const resolvedUserId = await resolveUserId(userId);
    if (!resolvedUserId) return res.status(404).json({ message: 'User not found' });

    let cart = await Cart.findOne({ userId: resolvedUserId });
    if (!cart) cart = new Cart({ userId: resolvedUserId, items: [] });

    for (const p of products) {
      // p.id can be integer numId or ObjectID string
      const numId = parseInt(p.id);
      const product = isNaN(numId)
        ? await Product.findById(p.id)
        : await Product.findOne({ numId });
      if (!product) continue;

      const idx = cart.items.findIndex(i => i.productId.toString() === product._id.toString());
      if (idx >= 0) {
        cart.items[idx].quantity = p.quantity;
      } else {
        cart.items.push({ productId: product._id, quantity: p.quantity, price: product.price });
      }
    }
    await cart.save();
    res.json(cart);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};
