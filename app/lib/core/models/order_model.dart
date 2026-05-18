import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String status;
  final String paymentStatus;
  final double subtotal;
  final double discount;
  final double shippingFee;
  final double total;
  final String? couponCode;
  final Map<String, dynamic> addressSnapshot;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    this.status = 'pending',
    this.paymentStatus = 'unpaid',
    required this.subtotal,
    this.discount = 0.0,
    required this.shippingFee,
    required this.total,
    this.couponCode,
    required this.addressSnapshot,
    required this.items,
    required this.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    return OrderModel(
      id: id,
      orderNumber: map['orderNumber'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      paymentStatus: map['paymentStatus'] as String? ?? 'unpaid',
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      shippingFee: (map['shippingFee'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      couponCode: map['couponCode'] as String?,
      addressSnapshot: Map<String, dynamic>.from(map['addressSnapshot'] as Map? ?? {}),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'userId': userId,
      'status': status,
      'paymentStatus': paymentStatus,
      'subtotal': subtotal,
      'discount': discount,
      'shippingFee': shippingFee,
      'total': total,
      if (couponCode != null) 'couponCode': couponCode,
      'addressSnapshot': addressSnapshot,
      'items': items.map((e) => e.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class OrderItemModel {
  final String productId;
  final String variantId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.variantId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] as String? ?? '',
      variantId: map['variantId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'variantId': variantId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }
}
