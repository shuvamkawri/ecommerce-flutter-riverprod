import '../../domain/entities/product.dart';

// ProductModel — data-layer DTO that knows how to serialise/deserialise JSON.
//
// WHY extends Product (not a separate class):
//  • The model IS a Product — it adds JSON knowledge on top.
//  • Repositories return Product (domain type); the cast is safe because
//    ProductModel is-a Product.
//
// Static mock data lives here for the current static phase.
// TO SWITCH TO API: in ProductsRemoteDatasource, call GET /products and parse
// each item with ProductModel.fromJson(). No other layer changes.

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.category,
    required super.thumbnail,
    required super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      stock: json['stock'] as int,
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String,
      thumbnail: json['thumbnail'] as String,
      images: List<String>.from(json['images'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'brand': brand,
        'category': category,
        'thumbnail': thumbnail,
        'images': images,
      };

  // ── Static mock data ──────────────────────────────────────────────────────
  // Mirrors the shape of dummyjson.com /products so swapping to live API is trivial.
  static List<ProductModel> get mockProducts => [
        const ProductModel(
          id: 1,
          title: 'iPhone 15 Pro Max',
          description:
              'Apple iPhone 15 Pro Max with A17 Pro chip, titanium design, and Action button.',
          price: 1199.99,
          discountPercentage: 8.0,
          rating: 4.8,
          stock: 25,
          brand: 'Apple',
          category: 'smartphones',
          thumbnail: 'https://cdn.dummyjson.com/products/images/smartphones/iPhone%2015%20Pro%20Max/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/smartphones/iPhone%2015%20Pro%20Max/1.png',
          ],
        ),
        const ProductModel(
          id: 2,
          title: 'Samsung Galaxy S24 Ultra',
          description:
              'Samsung Galaxy S24 Ultra with Snapdragon 8 Gen 3 and built-in S Pen.',
          price: 1099.99,
          discountPercentage: 10.0,
          rating: 4.7,
          stock: 18,
          brand: 'Samsung',
          category: 'smartphones',
          thumbnail: 'https://cdn.dummyjson.com/products/images/smartphones/Samsung%20Galaxy%20S24%20Ultra/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/smartphones/Samsung%20Galaxy%20S24%20Ultra/1.png',
          ],
        ),
        const ProductModel(
          id: 3,
          title: 'Nike Air Max 270',
          description:
              'The Nike Air Max 270 delivers a super-soft ride with a large Air unit in the heel.',
          price: 149.99,
          discountPercentage: 15.0,
          rating: 4.5,
          stock: 60,
          brand: 'Nike',
          category: 'footwear',
          thumbnail: 'https://cdn.dummyjson.com/products/images/mens-shoes/Nike%20Air%20Max%20270/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/mens-shoes/Nike%20Air%20Max%20270/1.png',
          ],
        ),
        const ProductModel(
          id: 4,
          title: 'MacBook Pro 16" M3',
          description:
              'Apple MacBook Pro with M3 Pro chip, 18 GB RAM, and 512 GB SSD.',
          price: 2499.99,
          discountPercentage: 5.0,
          rating: 4.9,
          stock: 10,
          brand: 'Apple',
          category: 'laptops',
          thumbnail: 'https://cdn.dummyjson.com/products/images/laptops/Apple%20MacBook%20Pro%2016%20Inch%20Space%20Grey/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/laptops/Apple%20MacBook%20Pro%2016%20Inch%20Space%20Grey/1.png',
          ],
        ),
        const ProductModel(
          id: 5,
          title: 'Sony WH-1000XM5',
          description:
              'Industry-leading noise-cancelling wireless headphones with 30-hour battery.',
          price: 349.99,
          discountPercentage: 20.0,
          rating: 4.8,
          stock: 35,
          brand: 'Sony',
          category: 'audio',
          thumbnail: 'https://cdn.dummyjson.com/products/images/headphones/QCY%20H3/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/headphones/QCY%20H3/1.png',
          ],
        ),
        const ProductModel(
          id: 6,
          title: 'Adidas Ultraboost 23',
          description:
              'Premium running shoes with BOOST midsole and Primeknit upper.',
          price: 189.99,
          discountPercentage: 12.0,
          rating: 4.6,
          stock: 45,
          brand: 'Adidas',
          category: 'footwear',
          thumbnail: 'https://cdn.dummyjson.com/products/images/mens-shoes/Adidas%20AdiZero%20Adios%20Pro%203/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/mens-shoes/Adidas%20AdiZero%20Adios%20Pro%203/1.png',
          ],
        ),
        const ProductModel(
          id: 7,
          title: 'Samsung 65" QLED 4K TV',
          description:
              'Samsung 65-inch QLED 4K Smart TV with Neo Quantum Processor.',
          price: 1299.99,
          discountPercentage: 18.0,
          rating: 4.6,
          stock: 8,
          brand: 'Samsung',
          category: 'televisions',
          thumbnail: 'https://cdn.dummyjson.com/products/images/televisions/Samsung%2055%22%20Class%20QLED%204K/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/televisions/Samsung%2055%22%20Class%20QLED%204K/1.png',
          ],
        ),
        const ProductModel(
          id: 8,
          title: 'iPad Pro 12.9" M2',
          description:
              'Apple iPad Pro with M2 chip, Liquid Retina XDR display, and USB-C.',
          price: 1099.99,
          discountPercentage: 7.0,
          rating: 4.9,
          stock: 20,
          brand: 'Apple',
          category: 'tablets',
          thumbnail: 'https://cdn.dummyjson.com/products/images/tablets/Apple%20iPad%209th%20Generation/thumbnail.png',
          images: [
            'https://cdn.dummyjson.com/products/images/tablets/Apple%20iPad%209th%20Generation/1.png',
          ],
        ),
      ];

  static List<String> get mockCategories => [
        'All',
        'smartphones',
        'laptops',
        'tablets',
        'footwear',
        'audio',
        'televisions',
      ];
}
