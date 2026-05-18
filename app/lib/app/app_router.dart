import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/services/auth_providers.dart';
import 'app_shell.dart';
import '../../features/virtual_tryon/virtual_tryon_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/category_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/virtual_wardrobe_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/products_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  bool _requiresAuth(String path) {
    const protected = [
      '/checkout',
      '/profile',
      '/notifications',
      '/virtual-wardrobe',
      '/order-confirmation',
    ];
    return protected.any((p) => path.startsWith(p));
  }

  // Helper for smoother, premium page transitions that avoid stuttering
  // on heavy screens by using Opacity instead of Translation.
  Page<dynamic> _fadeTransitionPage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Smooth ease curve for natural feel
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 200),
    );
  }

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = ref.read(authStateProvider).value != null;
      final isAuthRoute =
          ['/login', '/onboarding', '/'].contains(state.uri.path);
      if (!isLoggedIn && !isAuthRoute && _requiresAuth(state.uri.path)) {
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => _fadeTransitionPage(
              state: state,
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: '/products',
            builder: (context, state) => ProductsScreen(
              featuredOnly: state.uri.queryParameters['featured'] == '1',
            ),
          ),
          GoRoute(
            path: '/category/:id',
            builder: (context, state) => CategoryScreen(
              categoryId: state.pathParameters['id'] ?? '',
            ),
          ),
          GoRoute(
            path: '/product/:id',
            pageBuilder: (context, state) => _fadeTransitionPage(
              state: state,
              child: ProductDetailScreen(
                productId: state.pathParameters['id'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/virtual-tryon/:productId',
            builder: (context, state) => VirtualTryOnScreen(
              productId: state.pathParameters['productId'] ?? '',
            ),
          ),
          GoRoute(
            path: '/virtual-wardrobe',
            builder: (context, state) => const VirtualWardrobeScreen(),
          ),
          GoRoute(
            path: '/cart',
            pageBuilder: (context, state) => _fadeTransitionPage(
              state: state,
              child: const CartScreen(),
            ),
          ),
          GoRoute(
            path: '/checkout',
            pageBuilder: (context, state) => _fadeTransitionPage(
              state: state,
              child: CheckoutScreen(
                // Receives server-validated promo discount passed from CartScreen
                promoDiscount:
                    (state.extra is double) ? state.extra as double : 0.0,
              ),
            ),
          ),
          GoRoute(
            path: '/order-confirmation/:orderId',
            pageBuilder: (context, state) => _fadeTransitionPage(
              state: state,
              child: OrderConfirmationScreen(
                orderId: state.pathParameters['orderId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/wishlist',
            builder: (context, state) => const WishlistScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
        ],
      ),
    ],
  );
});
