require('dotenv').config({ path: require('path').join(__dirname, '../.env') });
const mongoose = require('mongoose');
const connectDB = require('./config/db');
const User     = require('./models/User');
const Product  = require('./models/Product');
const Category = require('./models/Category');
const Counter  = require('./models/Counter');

const categories = [
  { name: 'smartphones', label: 'Smartphones' },
  { name: 'laptops',     label: 'Laptops' },
  { name: 'tablets',     label: 'Tablets' },
  { name: 'footwear',    label: 'Footwear' },
  { name: 'audio',       label: 'Audio' },
  { name: 'televisions', label: 'Televisions' },
];

const products = [
  { title: 'iPhone 15 Pro Max',    description: 'Apple iPhone 15 Pro Max with A17 Pro chip, titanium design, and Action button.', price: 1199.99, discountPercentage: 8,  rating: 4.8, stock: 25, brand: 'Apple',   category: 'smartphones', thumbnail: 'https://cdn.dummyjson.com/products/images/smartphones/iPhone%2015%20Pro%20Max/thumbnail.png',                          images: ['https://cdn.dummyjson.com/products/images/smartphones/iPhone%2015%20Pro%20Max/1.png'] },
  { title: 'Samsung Galaxy S24 Ultra', description: 'Samsung Galaxy S24 Ultra with Snapdragon 8 Gen 3 and built-in S Pen.',         price: 1099.99, discountPercentage: 10, rating: 4.7, stock: 18, brand: 'Samsung', category: 'smartphones', thumbnail: 'https://cdn.dummyjson.com/products/images/smartphones/Samsung%20Galaxy%20S24%20Ultra/thumbnail.png',              images: ['https://cdn.dummyjson.com/products/images/smartphones/Samsung%20Galaxy%20S24%20Ultra/1.png'] },
  { title: 'Nike Air Max 270',      description: 'Super-soft ride with a large Air unit in the heel.',                              price: 149.99,  discountPercentage: 15, rating: 4.5, stock: 60, brand: 'Nike',    category: 'footwear',    thumbnail: 'https://cdn.dummyjson.com/products/images/mens-shoes/Nike%20Air%20Max%20270/thumbnail.png',                          images: ['https://cdn.dummyjson.com/products/images/mens-shoes/Nike%20Air%20Max%20270/1.png'] },
  { title: 'MacBook Pro 16" M3',    description: 'Apple MacBook Pro with M3 Pro chip, 18 GB RAM, and 512 GB SSD.',                  price: 2499.99, discountPercentage: 5,  rating: 4.9, stock: 10, brand: 'Apple',   category: 'laptops',     thumbnail: 'https://cdn.dummyjson.com/products/images/laptops/Apple%20MacBook%20Pro%2016%20Inch%20Space%20Grey/thumbnail.png',   images: ['https://cdn.dummyjson.com/products/images/laptops/Apple%20MacBook%20Pro%2016%20Inch%20Space%20Grey/1.png'] },
  { title: 'Sony WH-1000XM5',       description: 'Industry-leading noise-cancelling wireless headphones with 30-hour battery.',     price: 349.99,  discountPercentage: 20, rating: 4.8, stock: 35, brand: 'Sony',    category: 'audio',       thumbnail: 'https://cdn.dummyjson.com/products/images/headphones/QCY%20H3/thumbnail.png',                                      images: ['https://cdn.dummyjson.com/products/images/headphones/QCY%20H3/1.png'] },
  { title: 'Adidas Ultraboost 23',  description: 'Premium running shoes with BOOST midsole and Primeknit upper.',                   price: 189.99,  discountPercentage: 12, rating: 4.6, stock: 45, brand: 'Adidas',  category: 'footwear',    thumbnail: 'https://cdn.dummyjson.com/products/images/mens-shoes/Adidas%20AdiZero%20Adios%20Pro%203/thumbnail.png',               images: ['https://cdn.dummyjson.com/products/images/mens-shoes/Adidas%20AdiZero%20Adios%20Pro%203/1.png'] },
  { title: 'Samsung 65" QLED 4K',  description: 'Samsung 65-inch QLED 4K Smart TV with Neo Quantum Processor.',                   price: 1299.99, discountPercentage: 18, rating: 4.6, stock: 8,  brand: 'Samsung', category: 'televisions', thumbnail: 'https://cdn.dummyjson.com/products/images/televisions/Samsung%2055%22%20Class%20QLED%204K/thumbnail.png',             images: ['https://cdn.dummyjson.com/products/images/televisions/Samsung%2055%22%20Class%20QLED%204K/1.png'] },
  { title: 'iPad Pro 12.9" M2',     description: 'Apple iPad Pro with M2 chip, Liquid Retina XDR display, and USB-C.',             price: 1099.99, discountPercentage: 7,  rating: 4.9, stock: 20, brand: 'Apple',   category: 'tablets',     thumbnail: 'https://cdn.dummyjson.com/products/images/tablets/Apple%20iPad%209th%20Generation/thumbnail.png',                    images: ['https://cdn.dummyjson.com/products/images/tablets/Apple%20iPad%209th%20Generation/1.png'] },
];

async function seed() {
  await connectDB();
  console.log('Connected — seeding…');

  await Promise.all([Counter.deleteMany({}), User.deleteMany({}), Product.deleteMany({}), Category.deleteMany({})]);

  // Admin user
  await User.create({ firstName: 'Admin', lastName: 'User', email: 'admin@example.com', password: 'admin123', role: 'admin', username: 'admin' });
  // Demo user
  await User.create({ firstName: 'John',  lastName: 'Doe',  email: 'john@example.com',  password: 'john123',  role: 'user',  username: 'johndoe' });

  await Category.insertMany(categories);
  // Products must be created sequentially so counter increments correctly
  for (const p of products) await Product.create(p);

  console.log('Seed complete');
  console.log('  Admin login: admin@example.com / admin123');
  console.log('  User  login: john@example.com  / john123');
  await mongoose.disconnect();
}

seed().catch(err => { console.error(err); process.exit(1); });
