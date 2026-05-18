import 'package:flutter/material.dart';

class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String brandId;
  final String categoryId;
  final double price;
  final double? salePrice;
  final String currency;
  final List<String> images;
  final List<String> colors;
  final List<String> sizes;
  final String? material;
  final String? gender;
  final String? fit;
  final String? occasion;
  final String? season;
  final String? careInstructions;
  final double ratingAvg;
  final int ratingCount;
  final int stock;
  final bool isFeatured;
  final bool isActive;
  final List<String> tags;

  List<Color> get colorObjects {
    return colors.map((c) {
      var hex = c.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    }).toList();
  }

  const ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.brandId,
    required this.categoryId,
    required this.price,
    this.salePrice,
    this.currency = 'EGP',
    this.images = const [],
    this.colors = const [],
    this.sizes = const [],
    this.material,
    this.gender,
    this.fit,
    this.occasion,
    this.season,
    this.careInstructions,
    this.ratingAvg = 0.0,
    this.ratingCount = 0,
    this.stock = 0,
    this.isFeatured = false,
    this.isActive = true,
    this.tags = const [],
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: map['name'] as String? ?? '',
      slug: map['slug'] as String? ?? '',
      description: map['description'] as String? ?? '',
      brandId: map['brandId'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      salePrice: (map['salePrice'] as num?)?.toDouble(),
      currency: map['currency'] as String? ?? 'EGP',
      images: List<String>.from(map['images'] ?? []),
      colors: List<String>.from(map['colors'] ?? []),
      sizes: List<String>.from(map['sizes'] ?? []),
      material: map['material'] as String?,
      gender: map['gender'] as String?,
      fit: map['fit'] as String?,
      occasion: map['occasion'] as String?,
      season: map['season'] as String?,
      careInstructions: map['careInstructions'] as String?,
      ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: map['ratingCount'] as int? ?? 0,
      stock: map['stock'] as int? ?? 0,
      isFeatured: map['isFeatured'] as bool? ?? false,
      isActive: map['isActive'] as bool? ?? true,
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'brandId': brandId,
      'categoryId': categoryId,
      'price': price,
      if (salePrice != null) 'salePrice': salePrice,
      'currency': currency,
      'images': images,
      'colors': colors,
      'sizes': sizes,
      if (material != null) 'material': material,
      if (gender != null) 'gender': gender,
      if (fit != null) 'fit': fit,
      if (occasion != null) 'occasion': occasion,
      if (season != null) 'season': season,
      if (careInstructions != null) 'careInstructions': careInstructions,
      'ratingAvg': ratingAvg,
      'ratingCount': ratingCount,
      'stock': stock,
      'isFeatured': isFeatured,
      'isActive': isActive,
      'tags': tags,
    };
  }
}
