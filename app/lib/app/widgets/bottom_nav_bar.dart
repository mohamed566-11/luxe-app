import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    // Get location robustly
    final state = GoRouterState.of(context);
    final String location = state.uri.path;

    const items = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home', location: '/home'),
      _NavItem(icon: Icons.search_outlined, activeIcon: Icons.search_rounded, label: 'Search', location: '/search'),
      _NavItem(icon: Icons.favorite_outline, activeIcon: Icons.favorite_rounded, label: 'Wishlist', location: '/wishlist'),
      _NavItem(icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag_rounded, label: 'Cart', location: '/cart'),
      _NavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profile', location: '/profile'),
    ];

    // Accurate index matching
    final int currentIndex = items.indexWhere((item) => location.startsWith(item.location));
    final effectiveIndex = currentIndex == -1 ? 0 : currentIndex;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            border: Border(top: BorderSide(color: Colors.black.withOpacity(0.05), width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (int i = 0; i < items.length; i++)
                    _PremiumNavItem(
                      item: items[i],
                      isActive: i == effectiveIndex,
                      onTap: () => context.go(items[i].location),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumNavItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _PremiumNavItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 65,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Icon with scale transition
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.all(isActive ? 6 : 0),
              decoration: BoxDecoration(
                color: isActive ? AppColors.orange.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isActive ? item.activeIcon : item.icon,
                size: 24,
                color: isActive ? AppColors.orange : const Color(0xFF1A1A1A).withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 4),
            // Text with weight transition
            Text(
              item.label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.orange : const Color(0xFF1A1A1A).withOpacity(0.4),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String location;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.location,
  });
}
