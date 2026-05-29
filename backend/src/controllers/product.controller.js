const Product = require('../models/Product');

exports.getAll = async (req, res) => {
  try {
    const limit  = Math.min(parseInt(req.query.limit)  || 30, 100);
    const skip   = parseInt(req.query.skip)   || 0;
    const sortBy = req.query.sortBy || 'numId';
    const order  = req.query.order === 'asc' ? 1 : -1;
    const [products, total] = await Promise.all([
      Product.find().sort({ [sortBy]: order }).skip(skip).limit(limit),
      Product.countDocuments(),
    ]);
    res.json({ products, total, skip, limit });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getById = async (req, res) => {
  try {
    const numId = parseInt(req.params.id);
    const product = isNaN(numId)
      ? await Product.findById(req.params.id)
      : await Product.findOne({ numId });
    if (!product) return res.status(404).json({ message: 'Product not found' });
    res.json(product);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.search = async (req, res) => {
  try {
    const q     = req.query.q || '';
    const limit = Math.min(parseInt(req.query.limit) || 30, 100);
    const skip  = parseInt(req.query.skip)  || 0;
    const regex  = new RegExp(q, 'i');
    const filter = { $or: [{ title: regex }, { description: regex }, { brand: regex }] };
    const [products, total] = await Promise.all([
      Product.find(filter).skip(skip).limit(limit),
      Product.countDocuments(filter),
    ]);
    res.json({ products, total, skip, limit });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getCategories = async (req, res) => {
  try {
    const cats = await Product.distinct('category');
    res.json(cats.sort());
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getByCategory = async (req, res) => {
  try {
    const limit  = Math.min(parseInt(req.query.limit) || 30, 100);
    const skip   = parseInt(req.query.skip)  || 0;
    const filter = { category: req.params.category.toLowerCase() };
    const [products, total] = await Promise.all([
      Product.find(filter).skip(skip).limit(limit),
      Product.countDocuments(filter),
    ]);
    res.json({ products, total, skip, limit });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.create = async (req, res) => {
  try {
    const product = await Product.create(req.body);
    res.status(201).json(product);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

exports.update = async (req, res) => {
  try {
    const numId = parseInt(req.params.id);
    const product = isNaN(numId)
      ? await Product.findByIdAndUpdate(req.params.id, req.body, { new: true, runValidators: true })
      : await Product.findOneAndUpdate({ numId }, req.body, { new: true, runValidators: true });
    if (!product) return res.status(404).json({ message: 'Product not found' });
    res.json(product);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

exports.remove = async (req, res) => {
  try {
    const numId = parseInt(req.params.id);
    const product = isNaN(numId)
      ? await Product.findByIdAndDelete(req.params.id)
      : await Product.findOneAndDelete({ numId });
    if (!product) return res.status(404).json({ message: 'Product not found' });
    res.json({ message: 'Product deleted', id: req.params.id });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
