const mongoose = require('mongoose');
const Counter  = require('./Counter');

const productSchema = new mongoose.Schema({
  numId:              { type: Number, unique: true },
  title:              { type: String, required: true, trim: true },
  description:        { type: String, required: true },
  price:              { type: Number, required: true, min: 0 },
  discountPercentage: { type: Number, default: 0, min: 0, max: 100 },
  rating:             { type: Number, default: 0, min: 0, max: 5 },
  stock:              { type: Number, required: true, min: 0 },
  brand:              { type: String, default: '' },
  category:           { type: String, required: true, lowercase: true, trim: true },
  thumbnail:          { type: String, default: '' },
  images:             [{ type: String }],
}, { timestamps: true });

productSchema.index({ title: 'text', description: 'text', brand: 'text' });

productSchema.pre('save', async function (next) {
  if (this.isNew) {
    const counter = await Counter.findByIdAndUpdate('product', { $inc: { seq: 1 } }, { new: true, upsert: true });
    this.numId = counter.seq;
  }
  next();
});

productSchema.set('toJSON', {
  transform(doc, ret) {
    ret.id = ret.numId;
    delete ret.numId;
    delete ret._id;
    delete ret.__v;
    return ret;
  },
});

module.exports = mongoose.model('Product', productSchema);
