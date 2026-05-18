import 'package:flutter/material.dart';

class CartItemModel {
  final String id;
  final String productId;
  final String name;
  final String brand;
  final String imageUrl;
  final double price;
  final int quantity;
  final Color selectedColor;
  final String selectedSize;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    this.brand = '',
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.selectedColor,
    required this.selectedSize,
  });

  CartItemModel copyWith({
    String? id,
    String? productId,
    String? name,
    String? brand,
    String? imageUrl,
    double? price,
    int? quantity,
    Color? selectedColor,
    String? selectedSize,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'brand': brand,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'selectedColor': selectedColor.value,
      'selectedSize': selectedSize,
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity']?.toInt() ?? 1,
      selectedColor: Color(map['selectedColor'] ?? 0xFF000000),
      selectedSize: map['selectedSize'] ?? '',
    );
  }
}
