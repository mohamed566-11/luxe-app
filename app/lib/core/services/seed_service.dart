import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../app/data/mock_data.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedDatabase() async {
    debugPrint('🌱 Checking database seeding...');
    final existingProducts = await _db.collection('products').get();
    
    // Only seed if the database is empty, to prevent deleting and flickering the UI on every startup
    if (existingProducts.docs.isNotEmpty) {
      debugPrint('✅ Database already seeded. Skipping...');
      return;
    }

    debugPrint('🌱 Starting database seeding...');

    // 1. Seed Categories
    for (var i = 0; i < categories.length; i++) {
      final cat = categories[i];
      final catModel = CategoryModel(
        id: cat.id,
        name: cat.name,
        slug: cat.id,
        imageUrl: cat.icon, // using icon as image fallback
        sortOrder: i,
        isActive: true,
      );
      await _db.collection('categories').doc(cat.id).set(catModel.toMap());
    }

    // 2. Seed Products

    for (var p in products) {
      final isFeatured = products.indexOf(p) % 2 == 0; // Make every other product featured
      
      // Convert Flutter Colors to hex strings (e.g., FFFFFF)
      final hexColors = p.colors.map((c) {
        return c.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();
      }).toList();
      
      final prodModel = ProductModel(
        id: p.id,
        name: p.name,
        slug: p.name.toLowerCase().replaceAll(' ', '-'),
        description: p.description,
        brandId: p.brand,
        categoryId: p.categoryId,
        // originalPrice in mock_data is the full/higher price;
        // price in mock_data is the discounted/sale price.
        // ProductModel.price = full price, ProductModel.salePrice = discounted price.
        price: p.originalPrice ?? p.price,      // full (original) price
        salePrice: p.originalPrice != null ? p.price : null, // sale price (lower)
        images: [p.imageUrl],
        colors: hexColors,
        sizes: ['S', 'M', 'L'],
        ratingAvg: p.rating,
        ratingCount: 24,
        stock: 50,
        isFeatured: isFeatured,
        isActive: true,
      );
      await _db.collection('products').doc(p.id).set(prodModel.toMap());
    }
    debugPrint('✅ Database Seeded Successfully!');
  }
}
