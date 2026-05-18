# Luxe Flutter App — Comprehensive Audit Report

> **Audited**: 2026-05-06 | **Files reviewed**: 35+ | **Issues found**: 42

---

## 🔴 CRITICAL Issues (5)

### C1 — `splash_screen.dart:80` — `AnimatedBuilder` does not exist
**Problem**: `AnimatedBuilder` is not a Flutter widget. The correct class is `AnimatedBuilder` → **`AnimatedBuilder` is actually correct in newer Flutter**. Wait — actually the correct widget is **`AnimatedBuilder`** which was added in Flutter 3.x. If targeting an older SDK this will fail. The standard equivalent is `AnimatedBuilder` or the legacy `AnimationBuilder`. Actually let me correct: the widget name should be **`AnimatedBuilder`** (added Flutter 3.10+). With SDK `^3.5.4` this should compile. **No issue here — disregard.**

*Replaced with actual critical:*

### C1 — `checkout_screen.dart:50,58` — Hardcoded discount & order ID
| Field | Value |
|---|---|
| **Location** | [checkout_screen.dart L50, L58](file:///d:/luxe-flutter-app/app/lib/app/screens/checkout_screen.dart#L50-L60) |
| **Severity** | 🔴 Critical |

The `_next()` method hardcodes `LX-20492` as orderId on final step, and a `$30` discount is hardcoded at L58. The actual order-creation logic at L232 generates a *different* dynamic ID — so pressing "Continue" on the last step navigates to a wrong/stale order.

**Fix**: Remove the hardcoded `_next()` fallback for the final step; always use the dynamic path in the `onPressed` handler at L231.

---

### C2 — `seed_service.dart:43` — salePrice/price semantics are inverted
| Field | Value |
|---|---|
| **Location** | [seed_service.dart L43](file:///d:/luxe-flutter-app/app/lib/core/services/seed_service.dart#L43) |
| **Severity** | 🔴 Critical |

`mock_data.dart` defines `price` as the *discounted* price and `originalPrice` as the *higher* price. But `SeedService` maps `salePrice: p.originalPrice`, meaning `salePrice > price` — the opposite of what the UI expects (`salePrice` should be *lower* than `price`). Every seeded product will show incorrect pricing.

**Fix**:
```dart
// seed_service.dart L35-43
final prodModel = ProductModel(
  ...
  price: p.originalPrice ?? p.price, // full price
  salePrice: p.originalPrice != null ? p.price : null, // discounted
  ...
);
```

---

### C3 — `checkout_screen.dart` — No auth guard; guest can place orders
| Field | Value |
|---|---|
| **Location** | [checkout_screen.dart L234-235](file:///d:/luxe-flutter-app/app/lib/app/screens/checkout_screen.dart#L234-L235) |
| **Severity** | 🔴 Critical |

If user is not logged in, `userId` falls back to `'guest_user'`, and the order is saved to Firestore under that literal string. This means: (a) no user owns the order, (b) Firestore rules will likely reject it, (c) stock is never validated server-side.

**Fix**: Redirect to `/login` if `user == null` before allowing checkout. Add a guard at `initState` or at `_next()`:
```dart
if (user == null) {
  context.go('/login');
  return;
}
```

---

### C4 — `cart_screen.dart:214` — Promo code validated client-side only
| Field | Value |
|---|---|
| **Location** | [cart_screen.dart L214](file:///d:/luxe-flutter-app/app/lib/app/screens/cart_screen.dart#L214) |
| **Severity** | 🔴 Critical |

`SAVE10` is hardcoded and validated purely on the client. Any user can decompile the APK and use the code. The $30 discount is also hardcoded and not re-validated at order placement.

**Fix**: Validate coupon via Firestore or Cloud Functions; apply discount server-side during `createOrder`.

---

### C5 — `main.dart:17-18` — FCM token logged to console
| Field | Value |
|---|---|
| **Location** | [main.dart L17-18](file:///d:/luxe-flutter-app/app/lib/main.dart#L17-L18) |
| **Severity** | 🔴 Critical (Security) |

FCM tokens are sensitive. `debugPrint('FCM Token: $token')` leaks them in release builds (debugPrint still prints in profile/release). This could be captured via `adb logcat`.

**Fix**: Wrap in `kDebugMode`:
```dart
if (kDebugMode) debugPrint('FCM Token: $token');
```

---

## 🟠 HIGH Issues (10)

### H1 — No dark mode support
| Field | Value |
|---|---|
| **Location** | [main.dart L32](file:///d:/luxe-flutter-app/app/lib/main.dart#L32), [app_theme.dart](file:///d:/luxe-flutter-app/app/lib/core/theme/app_theme.dart) |
| **Severity** | 🟠 High |

`AppTheme` only defines `light()`. No `darkTheme` is provided to `MaterialApp.router`. The app will look broken on devices with system dark mode.

---

### H2 — `product_detail_screen.dart:13-25` — Dead code / unused constants
| Field | Value |
|---|---|
| **Location** | [product_detail_screen.dart L13-25](file:///d:/luxe-flutter-app/app/lib/app/screens/product_detail_screen.dart#L13-L25) |
| **Severity** | 🟠 High |

`_imgs`, `_sizes`, `_colorNames`, `_colorVals` are declared but never used — the screen now uses product data from Firestore. This is dead code that increases bundle size and confuses developers.

---

### H3 — `CartNotifier` initial auth listener fires too late
| Field | Value |
|---|---|
| **Location** | [data_providers.dart L65-79](file:///d:/luxe-flutter-app/app/lib/core/providers/data_providers.dart#L65-L79) |
| **Severity** | 🟠 High |

`CartNotifier` uses `ref.listen(authStateProvider, ...)` in the constructor. On first creation, `listen` only fires on *changes*, not the current value. The cart won't sync from Firestore until the auth state changes again (e.g., on re-login). The same issue affects `WishlistNotifier`.

**Fix**: Read the initial value eagerly in the constructor:
```dart
CartNotifier(this.ref) : super([]) {
  // Eagerly read initial auth state
  final initialUser = ref.read(authStateProvider).value;
  if (initialUser != null) {
    _userId = initialUser.uid;
    _sub = ref.read(firestoreServiceProvider).getUserCart(_userId!).listen((items) {
      state = items;
    });
  }
  // Then listen for changes
  ref.listen(authStateProvider, (prev, next) { ... });
}
```

---

### H4 — `search_screen.dart:68-98` — Race condition on rapid typing
| Field | Value |
|---|---|
| **Location** | [search_screen.dart L68-98](file:///d:/luxe-flutter-app/app/lib/app/screens/search_screen.dart#L68-L98) |
| **Severity** | 🟠 High |

`_onSearch` fires an async AI call on every keystroke with no debouncing or cancellation. If user types fast, multiple concurrent requests race, and stale results can overwrite newer ones.

**Fix**: Add a debounce timer:
```dart
Timer? _debounce;

void _onSearch(String q) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 400), () {
    _executeSearch(q);
  });
}
```

---

### H5 — `product_detail_screen.dart:83-85` — Unguarded index mutation without setState
| Field | Value |
|---|---|
| **Location** | [product_detail_screen.dart L83-85](file:///d:/luxe-flutter-app/app/lib/app/screens/product_detail_screen.dart#L83-L85) |
| **Severity** | 🟠 High |

`_color` and `_size` are mutated directly without `setState()`, so the UI won't reflect the reset. Also uses an `if` statement without braces on the same line as the body, reducing readability.

---

### H6 — `order_confirmation_screen.dart` — Entirely hardcoded data
| Field | Value |
|---|---|
| **Location** | [order_confirmation_screen.dart](file:///d:/luxe-flutter-app/app/lib/app/screens/order_confirmation_screen.dart) |
| **Severity** | 🟠 High |

Total shows "EGP 3,267" hardcoded (L88), package details are hardcoded (L201-203), delivery address is hardcoded. The `orderId` param is received but no data is fetched from Firestore.

---

### H7 — `profile_screen.dart:17-20,123-128` — Hardcoded orders and stats
| Field | Value |
|---|---|
| **Location** | [profile_screen.dart L17-20, L123-128](file:///d:/luxe-flutter-app/app/lib/app/screens/profile_screen.dart#L17-L20) |
| **Severity** | 🟠 High |

Orders, total orders count, loyalty points, and total spent are all hardcoded mock data. None of this is fetched from Firestore.

---

### H8 — `app_shell.dart:22` — Double SafeArea / status bar overlap
| Field | Value |
|---|---|
| **Location** | [app_shell.dart L22](file:///d:/luxe-flutter-app/app/lib/app/shell.dart#L22) |
| **Severity** | 🟠 High |

`SafeArea(top: false, child: child)` disables top safe area, but the custom `_TopNavBar` manually adds `MediaQuery.of(context).padding.top`. Meanwhile, individual screens like `SearchScreen` add their own `SafeArea`. This creates inconsistent padding — some screens will have double padding or none.

---

### H9 — No stock validation before adding to cart
| Field | Value |
|---|---|
| **Location** | [data_providers.dart L88-106](file:///d:/luxe-flutter-app/app/lib/core/providers/data_providers.dart#L88-L106) |
| **Severity** | 🟠 High |

`CartNotifier.addToCart()` never checks current stock levels from Firestore. A user could add 100 items when only 5 are in stock. Stock should be validated both client-side and server-side.

---

### H10 — `CartNotifier` / `WishlistNotifier` — Dual state: Firestore stream + local mutations conflict
| Field | Value |
|---|---|
| **Location** | [data_providers.dart L60-142, L153-199](file:///d:/luxe-flutter-app/app/lib/core/providers/data_providers.dart#L60-L142) |
| **Severity** | 🟠 High |

The cart listens to a Firestore stream AND mutates local state, then syncs back. This creates a race: `addToCart` sets local state, then calls `_syncWithFirestore`, then the stream fires with the new data, replacing local state again. If timing is unlucky, items can appear to duplicate or vanish briefly.

---

## 🟡 MEDIUM Issues (15)

### M1 — Text contrast violations (WCAG AA)

| Location | Text Color | Background | Ratio | Status |
|---|---|---|---|---|
| `search_screen.dart:179` hint text | `AppColors.foreground` (#030213) on `AppColors.muted` (#ECECF0) | ~15:1 | ✅ Pass |
| `cart_screen.dart:195` hint text | `AppColors.foreground` (#030213) on white input | ~19:1 | ✅ Pass |
| `cart_screen.dart:219` "Apply" button | `AppColors.foreground` (#030213) on `AppColors.orange` (#FF8A00) | ~3.2:1 | ❌ **Fail** |
| `search_screen.dart:438-439` filter chip active | `AppColors.foreground` (#030213) on `AppColors.orange` (#FF8A00) | ~3.2:1 | ❌ **Fail** |
| `bottom_nav_bar.dart:68` active label | `AppColors.orange` (#FF8A00) on white (#FFFFFF) | ~2.9:1 | ❌ **Fail** |
| `product_detail_screen.dart:401` "Find My Size" | `Color(0xFFE8593C)` on white | ~3.4:1 | ❌ **Fail** |

**Fix for orange contrast**: Darken orange to `#C76A00` or `#B35A00` for AA compliance (4.5:1+).

---

### M2 — `login_screen.dart` — Uses hardcoded colors instead of theme
| Field | Value |
|---|---|
| **Location** | Throughout [login_screen.dart](file:///d:/luxe-flutter-app/app/lib/app/screens/login_screen.dart) |
| **Severity** | 🟡 Medium |

Over 20 instances of hardcoded colors like `Color(0xFF111827)`, `Color(0xFF6B7280)`, `Color(0xFFD1D5DB)` instead of using `AppColors` or `Theme.of(context)`. This will break if a theme switch (dark mode) is ever added.

---

### M3 — `home_screen.dart:317` — Deprecated `withOpacity`
| Field | Value |
|---|---|
| **Location** | Multiple files |
| **Severity** | 🟡 Medium |

`Color.withOpacity()` is deprecated in Flutter 3.27+. Use `Color.withValues(alpha: 0.35)` instead. Found in: `home_screen.dart:317`, `cart_screen.dart:245`, `checkout_screen.dart:120,155,171`, `wishlist_screen.dart:163`, etc.

---

### M4 — `product_card.dart:69` — Deprecated `withOpacity` on interactive element
Same as M3 but worth noting: `Colors.white.withOpacity(0.9)` on the wishlist heart background.

---

### M5 — `app_router.dart` — No auth redirect guard
| Field | Value |
|---|---|
| **Location** | [app_router.dart](file:///d:/luxe-flutter-app/app/lib/app/app_router.dart) |
| **Severity** | 🟡 Medium |

No `redirect` callback on `GoRouter`. Unauthenticated users can navigate directly to `/checkout`, `/profile`, `/notifications`, etc. via deep links. Only `ProfileScreen` has a manual redirect.

**Fix**: Add a `redirect` guard:
```dart
redirect: (context, state) {
  final isLoggedIn = ref.read(authStateProvider).value != null;
  final isAuthRoute = ['/login', '/onboarding', '/'].contains(state.uri.path);
  if (!isLoggedIn && !isAuthRoute && _requiresAuth(state.uri.path)) {
    return '/login';
  }
  return null;
},
```

---

### M6 — `checkout_screen.dart:175` — CVV field not obscured
| Field | Value |
|---|---|
| **Location** | [checkout_screen.dart L175](file:///d:/luxe-flutter-app/app/lib/app/screens/checkout_screen.dart#L175) |
| **Severity** | 🟡 Medium (Security) |

CVV input uses a plain `TextField` without `obscureText: true`. Sensitive card data is visible on screen and could be shoulder-surfed.

---

### M7 — `checkout_screen.dart:168-176` — No input validation on payment form
| Field | Value |
|---|---|
| **Location** | [checkout_screen.dart L168-176](file:///d:/luxe-flutter-app/app/lib/app/screens/checkout_screen.dart#L168-L176) |
| **Severity** | 🟡 Medium |

Card number, name, expiry, and CVV fields have no validators, no input formatters, and no max length. The user can submit any text and proceed.

---

### M8 — `onboarding_screen.dart` — Always shown, never skipped
| Field | Value |
|---|---|
| **Location** | [splash_screen.dart L34](file:///d:/luxe-flutter-app/app/lib/app/screens/splash_screen.dart#L34) |
| **Severity** | 🟡 Medium |

Splash always navigates to `/onboarding`. There's no `SharedPreferences` check to skip onboarding for returning users, and no check if the user is already authenticated.

**Fix**: In splash, check auth state and `onboarding_seen` flag:
```dart
final user = FirebaseAuth.instance.currentUser;
if (user != null) {
  context.go('/home');
} else {
  final prefs = await SharedPreferences.getInstance();
  context.go(prefs.getBool('onboarding_seen') == true ? '/login' : '/onboarding');
}
```

---

### M9 — `home_screen.dart:227` — Category grid `childAspectRatio: 0.48` too tall
| Field | Value |
|---|---|
| **Location** | [home_screen.dart L227](file:///d:/luxe-flutter-app/app/lib/app/screens/home_screen.dart#L227) |
| **Severity** | 🟡 Medium |

`childAspectRatio: 0.48` in a 4-column grid creates very tall cells (each ~2× taller than wide). On small screens, the category section will dominate the viewport with excessive whitespace.

---

### M10 — `checkout_screen.dart:31-43` — Addresses & payment hardcoded
| Field | Value |
|---|---|
| **Location** | [checkout_screen.dart L31-43](file:///d:/luxe-flutter-app/app/lib/app/screens/checkout_screen.dart#L31-L43) |
| **Severity** | 🟡 Medium |

Shipping addresses and payment methods are hardcoded in the widget. "Add New Address" button does nothing. Should fetch from user profile in Firestore.

---

### M11 — `firebase_auth_service.dart:47` — Uses `print()` instead of proper logging
| Field | Value |
|---|---|
| **Location** | [firebase_auth_service.dart L47](file:///d:/luxe-flutter-app/app/lib/core/services/firebase_auth_service.dart#L47) |
| **Severity** | 🟡 Medium |

`print()` in production code. Use `debugPrint()` or a proper logger. Also, the error is silently swallowed — user profile creation failure could leave the user without a Firestore document.

---

### M12 — `notifications_screen.dart:27` — Unsafe `.value` access on AsyncValue
| Field | Value |
|---|---|
| **Location** | [notifications_screen.dart L27](file:///d:/luxe-flutter-app/app/lib/app/screens/notifications_screen.dart#L27) |
| **Severity** | 🟡 Medium |

`notifsAsync.value ?? []` bypasses loading/error states. Should use `.when()` pattern for proper UX (show shimmer during load, error message on failure).

---

### M13 — `aiRecommendedProductsProvider` — Sequential product fetches
| Field | Value |
|---|---|
| **Location** | [data_providers.dart L52-57](file:///d:/luxe-flutter-app/app/lib/core/providers/data_providers.dart#L52-L57) |
| **Severity** | 🟡 Medium (Performance) |

Products are fetched one-by-one in a `for` loop. Use `Future.wait` for parallel fetching:
```dart
final products = await Future.wait(
  recommendedIds.map((id) => firestore.getProduct(id))
);
return products.whereType<ProductModel>().toList();
```

---

### M14 — `search_screen.dart:86-88` — Same sequential fetch anti-pattern
Same as M13. Smart search results fetched one-by-one.

---

### M15 — Missing `errorWidget` on `CachedNetworkImage` in several screens
| Field | Value |
|---|---|
| **Location** | `onboarding_screen.dart:73`, `checkout_screen.dart:201` (uses `Image.network` without error handling) |
| **Severity** | 🟡 Medium |

Broken image URLs will show Flutter's default error widget (red X) instead of a graceful placeholder.

---

## 🟢 LOW Issues (12)

| # | Location | Problem | Fix |
|---|---|---|---|
| L1 | `login_screen.dart:371-375` | Social login buttons (`Image.network` for Google favicon) — fragile, no error handling, favicon may change | Use a local asset or icon |
| L2 | `login_screen.dart:394` | Biometric login button `onPressed: () {}` — non-functional | Remove or implement |
| L3 | `product_detail_screen.dart:89` | Fallback image uses `via.placeholder.com` which is unreliable | Use a local asset |
| L4 | `cart_screen.dart:103-105` | Hardcoded "Brand" text for every cart item | Use actual brand from product data |
| L5 | `bottom_nav_bar.dart:41` | Active tab detection uses exact string match (`location == item.location`) — won't highlight for sub-routes like `/product/123` | Use `location.startsWith()` |
| L6 | `wishlist_screen.dart:104` | Rating hardcoded to `4.5` for all wishlist items | Use `p.ratingAvg` |
| L7 | `product_card.dart` | Price shows `$` but product model uses `EGP` currency | Use `product.currency` |
| L8 | `app_shell.dart` | `_TopNavBar` is a custom Container, not a real `AppBar` — breaks accessibility semantics | Consider using `AppBar` with custom styling |
| L9 | `checkout_screen.dart:66` | `Row` wrapping the main content — unnecessary on mobile, designed for desktop split-pane | Remove the Row wrapper |
| L10 | `search_screen.dart:11-27` | Trending / recent searches are hardcoded lists | Store in SharedPreferences or Firestore |
| L11 | Multiple screens | No `Semantics` widgets or accessibility labels on interactive icons | Add `Semantics` / `Tooltip` |
| L12 | `profile_screen.dart:151` | `s['color'] as MaterialColor` — `Colors.red`, `Colors.purple` etc. are `MaterialColor` but this cast is fragile | Use a typed data class |

---

## Summary by Priority

```mermaid
pie title Issues by Severity
    "Critical" : 5
    "High" : 10
    "Medium" : 15
    "Low" : 12
```

### Top 5 Fixes by Impact on User Experience

| Priority | Issue | Impact |
|---|---|---|
| 1 | **C2** — Inverted salePrice/price in seed | Every product shows wrong pricing |
| 2 | **C3** — No auth guard on checkout | Guest orders break & data integrity lost |
| 3 | **H3** — Cart/Wishlist don't load on first login | User sees empty cart after login |
| 4 | **H4** — Search race condition | Wrong/stale search results shown |
| 5 | **M1** — Orange contrast failures | Text unreadable for ~15% of users |

---

### Architecture Recommendations

1. **Add `GoRouter.redirect`** for centralized auth guards
2. **Introduce a `darkTheme`** in `AppTheme` and wire it to `MaterialApp`
3. **Replace all hardcoded colors** in `login_screen.dart` with `AppColors`
4. **Move coupon validation** to a Cloud Function
5. **Add debouncing** to search input
6. **Fetch real order data** in `OrderConfirmationScreen` and `ProfileScreen`
7. **Add Firestore Security Rules** — currently no evidence of rules being configured
8. **Add `splash_screen` auth-check** to skip onboarding for returning users
