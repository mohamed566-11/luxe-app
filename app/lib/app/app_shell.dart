import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/auth_providers.dart';
import '../core/providers/data_providers.dart';
import 'widgets/bottom_nav_bar.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const _TopNavBar(),
      // H8 Fix: removed SafeArea(top: false) — AppBar already handles the
      // status-bar inset, so double-wrapping caused inconsistent padding.
      body: child,
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}

/// Sticky top app-bar implemented as a proper PreferredSizeWidget so Flutter
/// handles status-bar padding automatically (H8 Fix).
class _TopNavBar extends ConsumerWidget implements PreferredSizeWidget {
  const _TopNavBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final cartItemsCount = ref
        .watch(cartProvider)
        .fold<int>(0, (sum, item) => sum + item.quantity);
    final wishlistCount = ref.watch(wishlistProvider).length;
    final colors = Theme.of(context).colorScheme;

    return AppBar(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleSpacing: 16,
      centerTitle: false,
      title: GestureDetector(
        onTap: () => context.go('/home'),
        child: const PremiumLuxeLogo(),
      ),
      actions: [
        // Notifications bell with badge
        Builder(builder: (context) {
          final unreadCount = ref
              .watch(notificationsProvider)
              .valueOrNull
              ?.where((n) => !n.isRead)
              .length ?? 0;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Tooltip(
                message: 'Notifications',
                child: IconButton(
                  icon: Icon(Icons.notifications_outlined, color: colors.onSurface),
                  onPressed: () => context.go('/notifications'),
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }),
        // Wishlist with badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Tooltip(
              message: 'Wishlist',
              child: IconButton(
                icon: Icon(Icons.favorite_border, color: colors.onSurface),
                onPressed: () => context.go('/wishlist'),
              ),
            ),
            if (wishlistCount > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                      color: Colors.red, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      '$wishlistCount',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // Cart with badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Tooltip(
              message: 'Cart',
              child: IconButton(
                icon:
                    Icon(Icons.shopping_bag_outlined, color: colors.onSurface),
                onPressed: () => context.go('/cart'),
              ),
            ),
            if (cartItemsCount > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                      color: colors.onSurface, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      '$cartItemsCount',
                      style: TextStyle(
                          color: colors.surface,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // Profile
        Tooltip(
          message: 'Profile',
          child: IconButton(
            icon: Icon(Icons.person_outline, color: colors.onSurface),
            onPressed: () =>
                user == null ? context.go('/login') : context.go('/profile'),
          ),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: Theme.of(context).dividerColor),
      ),
    );
  }
}

/// ── Ultra Premium Animated Logo ──────────────────────────────────────────────
class PremiumLuxeLogo extends StatefulWidget {
  const PremiumLuxeLogo({super.key});

  @override
  State<PremiumLuxeLogo> createState() => _PremiumLuxeLogoState();
}

class _PremiumLuxeLogoState extends State<PremiumLuxeLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // Slow, elegant sweep
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1800),
      curve: Curves.easeOutCubic,
      builder: (context, introValue, child) {
        return Transform.translate(
          offset: Offset(-15 * (1 - introValue), 0),
          child: Opacity(
            opacity: introValue,
            child: AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, child) {
                final shimmerValue = _shimmerController.value;
                // Move the glint across the text. 
                // We use a wide range so it pauses between sweeps.
                final x = -1.5 + (shimmerValue * 3.5); 
                
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: const [
                        Color(0xFF111111), // Rich black
                        Color(0xFF111111), // Rich black
                        Color(0xFFDDDDDD), // Silver edge
                        Color(0xFFFFFFFF), // Brilliant white glint
                        Color(0xFFDDDDDD), // Silver edge
                        Color(0xFF111111), // Rich black
                        Color(0xFF111111), // Rich black
                      ],
                      stops: const [0.0, 0.42, 0.48, 0.5, 0.52, 0.58, 1.0],
                      begin: Alignment(x - 0.5, 0),
                      end: Alignment(x + 0.5, 0),
                    ).createShader(bounds);
                  },
                  child: Text(
                    'LUXE',
                    style: GoogleFonts.cinzel(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8.0,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
