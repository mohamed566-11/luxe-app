import 'package:flutter/material.dart';

class BannerItem {
  final String title;
  final String subtitle;
  final String imageUrl;

  const BannerItem(
      {required this.title, required this.subtitle, required this.imageUrl});
}

class CategoryItem {
  final String id;
  final String name;
  final String icon;

  const CategoryItem(
      {required this.id, required this.name, required this.icon});
}

class ProductItem {
  final String id;
  final String name;
  final String description;
  final String brand;
  final String categoryId;
  final double price;
  final double? originalPrice;
  final double rating;
  final String imageUrl;
  final List<Color> colors;

  const ProductItem({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.categoryId,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.imageUrl,
    required this.colors,
  });
}

const banners = [
  BannerItem(
    title: 'New Season Collection',
    subtitle: 'Shop Now',
    imageUrl: 'assets/images/home_banner.png',
  ),
  BannerItem(
    title: 'AI Try-On Now Live',
    subtitle: 'Try It',
    imageUrl: 'assets/images/onboarding_1.png',
  ),
  BannerItem(
    title: 'Sale Up to 70% Off',
    subtitle: 'Limited Time',
    imageUrl: 'assets/images/onboarding_2.png',
  ),
];

const categories = [
  CategoryItem(id: 'women', name: 'Women', icon: '👗'),
  CategoryItem(id: 'men', name: 'Men', icon: '👔'),
  CategoryItem(id: 'kids', name: 'Kids', icon: '👶'),
  CategoryItem(id: 'bags', name: 'Bags', icon: '👜'),
  CategoryItem(id: 'sport', name: 'Sport', icon: '⚽'),
  CategoryItem(id: 'sale', name: 'Sale', icon: '🏷️'),
];

const products = [
  // ── WOMEN FASHION ──
  ProductItem(
    id: 'w1',
    name: 'Elegant Summer Dress',
    description: 'A beautifully flowing, breathable summer dress designed for maximum comfort and style during warm weather.',
    brand: 'Luxe',
    categoryId: 'women',
    price: 129.99,
    originalPrice: 210,
    rating: 4.8,
    imageUrl: 'assets/images/women_dress_1.png',
    colors: [Color(0xFFFFFACD), Color(0xFFFFB6C1), Color(0xFFFFFFFF)], // Lemon, Light Pink, White
  ),
  ProductItem(
    id: 'w2',
    name: 'Oversized Winter Hoodie',
    description: 'Ultra-soft oversized winter hoodie with a plush interior to keep you warm and cozy all season long.',
    brand: 'Cozy',
    categoryId: 'women',
    price: 89.99,
    originalPrice: 150,
    rating: 4.6,
    imageUrl: 'assets/images/women_hoodie_1.png',
    colors: [Color(0xFF000000), Color(0xFFE6E6FA), Color(0xFF808080)], // Black, Lavender, Grey
  ),
  ProductItem(
    id: 'w3',
    name: 'Satin Blouse',
    description: 'A premium satin blouse with a smooth, glossy finish that elevates any evening or formal outfit.',
    brand: 'Mango',
    categoryId: 'women',
    price: 159.99,
    rating: 4.9,
    imageUrl: 'assets/images/women_blouse_1.png',
    colors: [Color(0xFFFFFFFF), Color(0xFF000000), Color(0xFFD4AF37)], // White, Black, Gold
  ),
  ProductItem(
    id: 'w4',
    name: 'Wool Coat',
    description: 'A classic, structured wool coat offering timeless elegance and exceptional warmth for cold winter days.',
    brand: 'Zara',
    categoryId: 'women',
    price: 119.99,
    originalPrice: 159.99,
    rating: 4.7,
    imageUrl: 'assets/images/women_coat_1.png',
    colors: [Color(0xFFC19A6B), Color(0xFF000000), Color(0xFFFFFFFF)], // Camel, Black, White
  ),
  ProductItem(
    id: 'w5',
    name: 'Crop Top',
    description: 'A trendy, form-fitting crop top that pairs perfectly with high-waisted jeans or skirts.',
    brand: 'H&M',
    categoryId: 'women',
    price: 79.99,
    rating: 4.5,
    imageUrl: 'assets/images/women_croptop_1.png',
    colors: [Color(0xFF000000), Color(0xFFFFFFFF), Color(0xFFFF69B4)], // Black, White, Hot Pink
  ),
  ProductItem(
    id: 'w6',
    name: 'Knit Sweater',
    description: 'A chunky, hand-crafted knit sweater that adds a touch of rustic charm and incredible warmth.',
    brand: 'Luxe',
    categoryId: 'women',
    price: 99.99,
    rating: 4.8,
    imageUrl: 'assets/images/women_sweater_1.png',
    colors: [Color(0xFFF5F5DC), Color(0xFF8B4513), Color(0xFF4169E1)], // Beige, Brown, Royal Blue
  ),

  // ── MEN FASHION ──
  ProductItem(
    id: 'm1',
    name: 'Oversized T-Shirt',
    description: 'A relaxed, oversized t-shirt made from heavy-weight cotton for a modern, structured streetwear look.',
    brand: 'Urban',
    categoryId: 'men',
    price: 69.99,
    originalPrice: 99.99,
    rating: 4.4,
    imageUrl: 'assets/images/men_tshirt_1.png',
    colors: [Color(0xFF000000), Color(0xFFFFFFFF), Color(0xFF808080)], // Black, White, Grey
  ),
  ProductItem(
    id: 'm2',
    name: 'Puffer Jacket',
    description: 'A high-performance, water-resistant puffer jacket designed to combat extreme cold without sacrificing style.',
    brand: 'North',
    categoryId: 'men',
    price: 249.99,
    rating: 4.9,
    imageUrl: 'assets/images/men_puffer_1.png',
    colors: [Color(0xFF000000), Color(0xFF000080), Color(0xFF556B2F)], // Black, Navy, Olive Green
  ),
  ProductItem(
    id: 'm3',
    name: 'Linen Summer Shirt',
    description: 'A lightweight, breathable linen shirt perfect for staying cool and looking sharp during summer vacations.',
    brand: 'Mango',
    categoryId: 'men',
    price: 129.99,
    originalPrice: 210,
    rating: 4.8,
    imageUrl: 'assets/images/men_shirt_1.png',
    colors: [Color(0xFFFFFFFF), Color(0xFFADD8E6), Color(0xFFF5F5DC)], // White, Light Blue, Beige
  ),
  ProductItem(
    id: 'm4',
    name: 'Street Hoodie',
    description: 'A staple streetwear hoodie featuring a comfortable fit, durable fabric, and a sleek, minimalist aesthetic.',
    brand: 'H&M',
    categoryId: 'men',
    price: 89.99,
    originalPrice: 150,
    rating: 4.6,
    imageUrl: 'assets/images/men_hoodie_1.png',
    colors: [Color(0xFF000000), Color(0xFF808080), Color(0xFF8B0000)], // Black, Grey, Dark Red
  ),
  ProductItem(
    id: 'm5',
    name: 'Cargo Pants',
    description: 'Durable and practical cargo pants with multiple utility pockets, crafted from high-quality canvas.',
    brand: 'Zara',
    categoryId: 'men',
    price: 159.99,
    rating: 4.9,
    imageUrl: 'assets/images/men_cargo_1.png',
    colors: [Color(0xFF556B2F), Color(0xFFF0E68C), Color(0xFF000000)], // Olive, Khaki, Black
  ),
  ProductItem(
    id: 'm6',
    name: 'Denim Jacket',
    description: 'An iconic, versatile denim jacket with a classic wash and rugged build that only gets better with age.',
    brand: 'Levis',
    categoryId: 'men',
    price: 199.99,
    originalPrice: 250,
    rating: 4.7,
    imageUrl: 'assets/images/men_denim_1.png',
    colors: [Color(0xFFADD8E6), Color(0xFF000080), Color(0xFF000000)], // Light Blue, Dark Blue, Black
  ),

  // ── KIDS FASHION ──
  ProductItem(
    id: 'k1',
    name: 'Kids Hoodie',
    description: 'A cozy, playful hoodie made from soft, hypoallergenic cotton to keep your child comfortable all day.',
    brand: 'Gap Kids',
    categoryId: 'kids',
    price: 39.99,
    originalPrice: 50.00,
    rating: 4.8,
    imageUrl: 'assets/images/kids_hoodie_1.png',
    colors: [Color(0xFFFF0000), Color(0xFF0000FF), Color(0xFFFFFF00)], // Red, Blue, Yellow
  ),
  ProductItem(
    id: 'k2',
    name: 'Cartoon Print T-Shirt',
    description: 'A vibrant, fun t-shirt featuring their favorite cartoon characters, designed with durable, breathable fabric.',
    brand: 'Disney',
    categoryId: 'kids',
    price: 19.99,
    rating: 4.6,
    imageUrl: 'assets/images/kids_tshirt_1.png',
    colors: [Color(0xFFFFFFFF), Color(0xFFFFA500), Color(0xFF008000)], // White, Orange, Green
  ),
  ProductItem(
    id: 'k3',
    name: 'Winter Jacket',
    description: 'A warm and insulated winter jacket with reflective strips for extra safety during dark winter days.',
    brand: 'North Kids',
    categoryId: 'kids',
    price: 89.99,
    originalPrice: 120.00,
    rating: 4.9,
    imageUrl: 'assets/images/kids_jacket_1.png',
    colors: [Color(0xFF000080), Color(0xFFFFC0CB), Color(0xFF000000)], // Navy, Pink, Black
  ),
  ProductItem(
    id: 'k4',
    name: 'Denim Overalls',
    description: 'Classic and durable denim overalls that are easy to put on and perfect for active playtime.',
    brand: 'OshKosh',
    categoryId: 'kids',
    price: 45.99,
    rating: 4.7,
    imageUrl: 'assets/images/kids_overalls_1.png',
    colors: [Color(0xFF4169E1), Color(0xFF000080)], // Royal Blue, Navy
  ),
  ProductItem(
    id: 'k5',
    name: 'Summer Dress',
    description: 'A light, floral summer dress that is perfect for family outings and warm sunny days.',
    brand: 'H&M Kids',
    categoryId: 'kids',
    price: 29.99,
    originalPrice: 40.00,
    rating: 4.5,
    imageUrl: 'assets/images/kids_dress_1.png',
    colors: [Color(0xFFFFB6C1), Color(0xFFFFFACD), Color(0xFFFFFFFF)], // Light Pink, Lemon, White
  ),
  ProductItem(
    id: 'k6',
    name: 'Knit Sweater',
    description: 'A soft, adorable knit sweater with playful patterns to keep your little one warm during chilly evenings.',
    brand: 'Zara Kids',
    categoryId: 'kids',
    price: 34.99,
    rating: 4.8,
    imageUrl: 'assets/images/kids_sweater_1.png',
    colors: [Color(0xFFF5F5DC), Color(0xFFFF69B4), Color(0xFF87CEEB)], // Beige, Hot Pink, Sky Blue
  ),
];

