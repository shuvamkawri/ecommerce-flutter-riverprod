const mongoose = require('mongoose');
const bcrypt   = require('bcryptjs');
const Counter  = require('./Counter');

const userSchema = new mongoose.Schema({
  numId:     { type: Number, unique: true },
  firstName: { type: String, required: true, trim: true },
  lastName:  { type: String, required: true, trim: true },
  username:  { type: String, unique: true, sparse: true, trim: true },
  email:     { type: String, required: true, unique: true, lowercase: true, trim: true },
  password:  { type: String, required: true, minlength: 6 },
  role:      { type: String, enum: ['user', 'admin'], default: 'user' },
  phone:     { type: String },
  image:     { type: String },
}, { timestamps: true });

userSchema.pre('save', async function (next) {
  if (this.isNew) {
    const counter = await Counter.findByIdAndUpdate('user', { $inc: { seq: 1 } }, { new: true, upsert: true });
    this.numId = counter.seq;
    if (!this.username) this.username = this.email.split('@')[0];
  }
  if (this.isModified('password')) {
    this.password = await bcrypt.hash(this.password, 10);
  }
  next();
});

userSchema.methods.comparePassword = function (plain) {
  return bcrypt.compare(plain, this.password);
};

userSchema.set('toJSON', {
  transform(doc, ret) {
    ret.id = ret.numId;
    delete ret.numId;
    delete ret._id;
    delete ret.__v;
    delete ret.password;
    return ret;
  },
});

module.exports = mongoose.model('User', userSchema);
