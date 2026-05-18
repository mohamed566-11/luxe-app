import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/user_profile.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/review_model.dart';
import '../models/notification_model.dart';

class FirebaseFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── USERS ─────────────────────────────────────────────────────────────
  Future<UserProfile?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUser(UserProfile user) async {
    await _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  // ─── PRODUCTS ──────────────────────────────────────────────────────────
  Stream<List<ProductModel>> getProductsStream({bool? featured}) {
    Query query = _db.collection('products').where('isActive', isEqualTo: true);
    if (featured == true) {
      query = query.where('isFeatured', isEqualTo: true);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
            ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<ProductModel?> getProduct(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return ProductModel.fromMap(doc.id, doc.data()!);
  }

  // ─── CATEGORIES ────────────────────────────────────────────────────────
  Stream<List<CategoryModel>> getCategoriesStream() {
    return _db
        .collection('categories')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              CategoryModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    });
  }

  // ─── ORDERS ────────────────────────────────────────────────────────────
  Future<void> createOrder(OrderModel order) async {
    await _db.collection('orders').doc(order.id).set(order.toMap());

    // Optionally also save a reference in the user's subcollection
    if (order.userId.isNotEmpty) {
      await _db
          .collection('users')
          .doc(order.userId)
          .collection('orders')
          .doc(order.id)
          .set(order.toMap());
    }
  }

  Future<OrderModel?> getOrder(String orderId) async {
    final doc = await _db.collection('orders').doc(orderId).get();
    if (!doc.exists || doc.data() == null) return null;
    return OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Stream<List<OrderModel>> getUserOrdersStream(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Descending
      return list;
    });
  }

  // ─── WISHLIST ──────────────────────────────────────────────────────────
  Stream<List<String>> getUserWishlist(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return [];
      final data = doc.data();
      if (data != null && data['wishlist'] != null) {
        return List<String>.from(data['wishlist']);
      }
      return [];
    });
  }

  Future<void> toggleWishlistItem(
      String userId, String productId, bool isAdding) async {
    final docRef = _db.collection('users').doc(userId);
    try {
      if (isAdding) {
        await docRef.update({
          'wishlist': FieldValue.arrayUnion([productId])
        });
      } else {
        await docRef.update({
          'wishlist': FieldValue.arrayRemove([productId])
        });
      }
    } catch (e) {
      // Document might not exist if they signed up previously but didn't get a user doc.
      await docRef.set({
        'wishlist': isAdding ? [productId] : [],
      }, SetOptions(merge: true));
    }
  }

  // ─── CART ──────────────────────────────────────────────────────────────
  Stream<List<CartItemModel>> getUserCart(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return [];
      final data = doc.data();
      if (data != null && data['cart'] != null) {
        final List<dynamic> cartData = data['cart'];
        return cartData
            .map((item) => CartItemModel.fromMap(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    });
  }

  Future<void> updateCart(String userId, List<CartItemModel> cart) async {
    final docRef = _db.collection('users').doc(userId);
    final cartList = cart.map((item) => item.toMap()).toList();
    await docRef.set({
      'cart': cartList,
    }, SetOptions(merge: true));
  }

  // ─── REVIEWS ───────────────────────────────────────────────────────────
  Stream<List<ReviewModel>> getProductReviews(String productId) {
    return _db
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Descending
      return list;
    });
  }

  Future<void> addReview(ReviewModel review) async {
    await _db.collection('reviews').doc(review.id).set(review.toMap());
  }

  // ─── NOTIFICATIONS ───────────────────────────────────────────────────────
  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> markNotificationAsRead(
      String userId, String notificationId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> createNotification(
    String userId, {
    required String title,
    required String body,
    required String type,
    String? imageUrl,
    Map<String, dynamic>? extraData,
  }) async {
    final ref =
        _db.collection('users').doc(userId).collection('notifications').doc();
    await ref.set({
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'imageUrl': imageUrl,
      if (extraData != null) 'extraData': extraData,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
