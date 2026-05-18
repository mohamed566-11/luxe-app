import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_firestore_service.dart';
import '../services/auth_providers.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/cart_item_model.dart';
import '../models/review_model.dart';
import '../models/order_model.dart';
import '../services/ai_service.dart';
import '../services/firebase_analytics_service.dart';
import '../services/firebase_notification_service.dart';
import '../models/notification_model.dart';
import '../models/user_profile.dart';

final firestoreServiceProvider = Provider<FirebaseFirestoreService>((ref) {
  return FirebaseFirestoreService();
});

final aiServiceProvider = Provider<AIService>((ref) => AIService());
final analyticsServiceProvider = Provider<FirebaseAnalyticsService>((ref) => FirebaseAnalyticsService());
final notificationServiceProvider = Provider<FirebaseNotificationService>((ref) => FirebaseNotificationService());

final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getProductsStream();
});

final productsByCategoryProvider = Provider<Map<String, List<ProductModel>>>((ref) {
  final products = ref.watch(productsProvider).valueOrNull ?? [];
  final map = <String, List<ProductModel>>{};
  for (final p in products) {
    map.putIfAbsent(p.categoryId, () => []).add(p);
  }
  return map;
});

final featuredProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getProductsStream(featured: true);
});

final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getCategoriesStream();
});

final productProvider = FutureProvider.family<ProductModel?, String>((ref, id) {
  return ref.watch(firestoreServiceProvider).getProduct(id);
});

final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).getUserNotifications(user.uid);
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  return ref.watch(firestoreServiceProvider).getUser(user.uid);
});

// M13 Fix (bonus): fetch recommended products in parallel with Future.wait
final aiRecommendedProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];

  final aiService = ref.read(aiServiceProvider);
  final recommendedIds = await aiService.getRecommendations(user.uid);

  final firestore = ref.read(firestoreServiceProvider);
  final results = await Future.wait(
    recommendedIds.map((id) => firestore.getProduct(id)),
  );
  return results.whereType<ProductModel>().toList();
});

// ─── ORDERS ──────────────────────────────────────────────────────────────────

final orderProvider = FutureProvider.family<OrderModel?, String>((ref, id) {
  return ref.watch(firestoreServiceProvider).getOrder(id);
});

final userOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).getUserOrdersStream(user.uid);
});

// ─── CART NOTIFIER ────────────────────────────────────────────────────────────

class CartNotifier extends StateNotifier<List<CartItemModel>> {
  final Ref ref;
  StreamSubscription<List<CartItemModel>>? _sub;
  String? _userId;
  // H10 Fix: flag to prevent the Firestore stream from overwriting a
  // local mutation that hasn't been persisted yet.
  bool _syncing = false;

  CartNotifier(this.ref) : super([]) {
    // H3 Fix: eagerly read the CURRENT auth state so the cart loads
    // immediately on first build — not only on the next auth change.
    final initialUser = ref.read(authStateProvider).value;
    if (initialUser != null) {
      _userId = initialUser.uid;
      _startListening();
    }

    // Then keep tracking future auth changes (login/logout).
    ref.listen(authStateProvider, (prev, next) {
      final user = next.value;
      if (user?.uid != _userId) {
        _userId = user?.uid;
        _sub?.cancel();
        _sub = null;
        if (_userId != null) {
          _startListening();
        } else {
          state = [];
        }
      }
    });
  }

  void _startListening() {
    _sub = ref.read(firestoreServiceProvider).getUserCart(_userId!).listen((items) {
      // H10 Fix: don't overwrite state while we're mid-mutation so we
      // don't undo a local update before it reaches Firestore.
      if (!_syncing) {
        state = items;
      }
    });
  }

  Future<void> _syncWithFirestore() async {
    if (_userId == null) return;
    _syncing = true;
    try {
      await ref.read(firestoreServiceProvider).updateCart(_userId!, state);
    } finally {
      _syncing = false;
    }
  }

  // H9 Fix: validate stock before adding to cart.
  Future<bool> addToCart(CartItemModel item, {int stock = 999}) async {
    final existingQty = state
        .where((i) =>
            i.productId == item.productId &&
            i.selectedColor == item.selectedColor &&
            i.selectedSize == item.selectedSize)
        .fold(0, (sum, i) => sum + i.quantity);

    final requestedQty = existingQty + item.quantity;
    if (requestedQty > stock) {
      // Return false so the UI can show a "Not enough stock" message.
      return false;
    }

    final index = state.indexWhere((i) =>
        i.productId == item.productId &&
        i.selectedColor == item.selectedColor &&
        i.selectedSize == item.selectedSize);

    if (index >= 0) {
      final existing = state[index];
      state = [
        ...state.sublist(0, index),
        existing.copyWith(quantity: existing.quantity + item.quantity),
        ...state.sublist(index + 1),
      ];
    } else {
      state = [...state, item];
    }
    await _syncWithFirestore();
    ref.read(analyticsServiceProvider).logAddToCart(item.productId, item.quantity);
    return true;
  }

  Future<void> updateQuantity(String id, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(id);
      return;
    }
    state = state.map((item) {
      if (item.id == id) return item.copyWith(quantity: quantity);
      return item;
    }).toList();
    await _syncWithFirestore();
  }

  Future<void> removeFromCart(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _syncWithFirestore();
    ref.read(analyticsServiceProvider).logRemoveFromCart(id);
  }

  Future<void> clearCart() async {
    state = [];
    await _syncWithFirestore();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  return CartNotifier(ref);
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (total, item) => total + (item.price * item.quantity));
});

final reviewsProvider = StreamProvider.family<List<ReviewModel>, String>((ref, productId) {
  return ref.watch(firestoreServiceProvider).getProductReviews(productId);
});

// ─── WISHLIST NOTIFIER ───────────────────────────────────────────────────────

class WishlistNotifier extends StateNotifier<List<String>> {
  final Ref ref;
  StreamSubscription<List<String>>? _sub;
  String? _userId;

  WishlistNotifier(this.ref) : super([]) {
    // H3 Fix: eagerly read initial auth state.
    final initialUser = ref.read(authStateProvider).value;
    if (initialUser != null) {
      _userId = initialUser.uid;
      _startListening();
    }

    ref.listen(authStateProvider, (prev, next) {
      final user = next.value;
      if (user?.uid != _userId) {
        _userId = user?.uid;
        _sub?.cancel();
        _sub = null;
        if (_userId != null) {
          _startListening();
        } else {
          state = [];
        }
      }
    });
  }

  void _startListening() {
    _sub = ref.read(firestoreServiceProvider).getUserWishlist(_userId!).listen((items) {
      state = items;
    });
  }

  void toggleWishlist(String productId) {
    if (_userId != null) {
      final isAdding = !state.contains(productId);
      ref.read(firestoreServiceProvider).toggleWishlistItem(_userId!, productId, isAdding);
      // Optimistic local update so UI responds instantly.
      if (isAdding) {
        state = [...state, productId];
      } else {
        state = state.where((id) => id != productId).toList();
      }
      // State will be confirmed/corrected by the Firestore stream.
    } else {
      // Local guest state
      if (state.contains(productId)) {
        state = state.where((id) => id != productId).toList();
      } else {
        state = [...state, productId];
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final wishlistProvider = StateNotifierProvider<WishlistNotifier, List<String>>((ref) {
  return WishlistNotifier(ref);
});
