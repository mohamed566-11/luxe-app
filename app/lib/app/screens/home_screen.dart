import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/models/product_model.dart';
import '../../core/models/category_model.dart';
import '../../core/providers/data_providers.dart';
import '../data/mock_data.dart' show banners; // Keep banners static for now
import '../widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // ── Cached font styles (avoids GoogleFonts lookup on every build) ──
  static final _titleStyle = GoogleFonts.playfairDisplay(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: const Color(0xFF1A1A1A),
  );
  static final _seeAllStyle = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
  );
  static final _bannerTitleStyle = GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    color: Colors.black,
  );
  static final _bannerSubtitleStyle = GoogleFonts.playfairDisplay(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: Colors.black,
  );
  static final _ctaStyle = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 1,
    color: Colors.white,
  );

  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentBanner = ValueNotifier<int>(0);

  @override
  void dispose() {
    _pageController.dispose();
    _currentBanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ── Hoist all provider watches to top of build() ──────────────
    final asyncCategories = ref.watch(categoriesProvider);
    final asyncProducts = ref.watch(productsProvider);

    return CustomScrollView(
      cacheExtent: 1000, // 🚀 Ultra Performance: Pre-builds items outside the viewport to eliminate scroll pop-in
      slivers: [
        // ── Hero Banner ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: RepaintBoundary(
            child: Column(
              children: [
                _buildHero(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // ── Products Grouped by Category (Lazy Loaded Vertical Stack) ────────
        _buildCategorySectionsSliver(asyncCategories, asyncProducts),

        const SliverToBoxAdapter(
          child: SizedBox(height: 40),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Hero Banner  (matches mobile layout: full-width image, gradient
  // overlay from transparent → black/60, title + "Shop Now" button)
  // ────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return SizedBox(
      height: 420,
      child: Stack(
        children: [
          // ── PageView ─────────────────────────────────────────────
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => _currentBanner.value = i,
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Full-cover image
                  Image.asset(
                    banner.imageUrl,
                    fit: BoxFit.cover,
                    cacheWidth: 800,
                    cacheHeight: 1200,
                  ),

                  // Light overlay instead of dark
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.white.withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),

                  // Title + CTA
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 80,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          banner.title.toUpperCase(),
                          style: _bannerTitleStyle,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          banner.subtitle,
                          style: _bannerSubtitleStyle,
                        ),
                        const SizedBox(height: 20),
                        // Glassmorphic CTA button
                        GestureDetector(
                          onTap: () => context.go('/products'),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.15)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'EXPLORE NOW',
                                    style: _ctaStyle,
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded,
                                      color: Colors.white, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          // ── Dot indicators ────────────────────────────────────────
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<int>(
              valueListenable: _currentBanner,
              builder: (context, currentIndex, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    banners.length,
                    (i) => GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          i,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: currentIndex == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              currentIndex == i ? Colors.black : Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Shop by Category
  // heading "Shop by Category" (22 / w600)
  // 4-column grid of circular emoji chips
  // ────────────────────────────────────────────────────────────────
  Widget _buildCategoryCards() {
    final asyncCategories = ref.watch(categoriesProvider);

    return asyncCategories.when(
      data: (allCategories) {
        final categories = allCategories;
        /*
        final categories = allCategories.where((c) {
          final name = c.name.toLowerCase();
          return !name.contains('women') &&
              !name.contains('kids') &&
              !name.contains('sports');
        }).toList();
        */

        if (categories.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: categories.length,
            // 🚀 Performance: fixed itemExtent makes scrolling ultra smooth
            itemExtent: 112.0,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return GestureDetector(
                onTap: () => context.go('/category/${cat.id}'),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(cat.imageUrl ?? '📦',
                          style: const TextStyle(fontSize: 32)),
                      const SizedBox(height: 8),
                      Text(
                        cat.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(
          height: 120, child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  // asyncCategories and asyncProducts are pre-watched at build() level and
  // passed in — no nested ref.watch calls inside this method.
  Widget _buildCategorySectionsSliver(
    AsyncValue<List<CategoryModel>> asyncCategories,
    AsyncValue<List<ProductModel>> asyncProducts,
  ) {
    return asyncCategories.when(
      data: (allCategories) {
        if (allCategories.isEmpty) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text("No categories found in the database."),
              ),
            ),
          );
        }

        return asyncProducts.when(
          data: (products) {
            final groupedProducts = ref.watch(productsByCategoryProvider);
            
            // 🚀 Performance: Filter categories in O(C) using Map keys instead of O(N*M) with products.any()
            final activeCategories = allCategories
                .where((c) => groupedProducts.containsKey(c.id))
                .toList();

            if (activeCategories.isEmpty) {
              return const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text("Categories loaded, but no matching products found."),
                  ),
                ),
              );
            }

            // 🚀 Truly lazy: itemBuilder builds widgets on-demand, not upfront
            return SliverList.builder(
              itemCount: activeCategories.length,
              itemBuilder: (context, index) {
                final cat = activeCategories[index];
                final catProducts = groupedProducts[cat.id] ?? [];
                
                if (catProducts.isEmpty) return const SizedBox.shrink();

                // 🚀 Performance: Each CategoryRow is already isolated by its own horizontal scroll.
                // Wrapping the whole row in RepaintBoundary here is redundant and heavy.
                return _buildCategoryRow(cat, catProducts);
              },
            );
          },
          loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
          error: (e, __) => SliverToBoxAdapter(child: Center(child: Text('Products error: $e'))),
        );
      },
      loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
      error: (e, __) => SliverToBoxAdapter(child: Center(child: Text('Categories error: $e'))),
    );
  }

  Widget _buildCategoryRow(
      CategoryModel category, List<ProductModel> products) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section Header ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: _titleStyle,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 32,
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.go('/category/${category.id}'),
                child: Row(
                  children: [
                    Text(
                      'See all',
                      style: _seeAllStyle,
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 12, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
        // ── Horizontal Product Scroll ────────────────────────────────
        SizedBox(
          height: 310,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: products.length,
            // 🚀 Ultra Performance: fixed itemExtent + no internal repaint boundaries
            itemExtent: 180.0,
            addRepaintBoundaries: false,
            addAutomaticKeepAlives: true,
            itemBuilder: (context, index) {
              final product = products[index];
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: ProductCard(
                  id: product.id,
                  imageUrl:
                      product.images.isNotEmpty ? product.images.first : '',
                  name: product.name,
                  price: product.salePrice ?? product.price,
                  originalPrice:
                      product.salePrice != null ? product.price : null,
                  currency: product.currency,
                  rating: product.ratingAvg,
                  colors: product.colorObjects,
                  onTap: () => context.go('/product/${product.id}'),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCategoryChip(CategoryModel cat) {
    return GestureDetector(
      onTap: () => context.go('/category/${cat.id}'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circle container
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.muted,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  cat.imageUrl ??
                      cat.slug, // fallback to slug if icon is missing
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            cat.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Featured Products
  // SectionHeader row + 2-col grid
  // ────────────────────────────────────────────────────────────────
  Widget _buildFeatured(List<ProductModel> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Featured Products',
              viewAllLocation: '/products?featured=1'),
          const SizedBox(height: 12),
          _buildProductList(products),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // New Arrivals
  // Muted background container (bg-muted/30 ≈ 35% opacity)
  // heading + subtitle on left, "View All" on right
  // 2-col product grid (first 4 items)
  // ────────────────────────────────────────────────────────────────
  Widget _buildNewArrivals(List<ProductModel> products) {
    return Container(
      color: AppColors.muted.withOpacity(0.35),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Arrivals',
                      style: _titleStyle,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Check out the latest trends',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.go('/products'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildProductList(products.take(4).toList()),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Best Sellers
  // SectionHeader row + 2-col grid (first 5 items, but 2-col on mobile)
  // ────────────────────────────────────────────────────────────────
  Widget _buildBestSellers(List<ProductModel> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Best Sellers'),
          const SizedBox(height: 12),
          _buildProductList(products.take(5).toList()),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Shared section header row: title left, "View All" right
  // ────────────────────────────────────────────────────────────────
  Widget _sectionHeader(String title, {String viewAllLocation = '/products'}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Container(
                width: 32,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => context.go(viewAllLocation),
          child: Row(
            children: [
              Text(
                'View All',
                style: _seeAllStyle,
              ),
              const SizedBox(width: 2),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 12, color: AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────
  // 2-column product grid
  // childAspectRatio 0.62 mirrors the 3:4 image + info below
  // ────────────────────────────────────────────────────────────────
  // Kept for backwards compatibility if called elsewhere.
  Widget _buildProductGrid(List<ProductModel> items) => _buildProductList(items);

  // Fixed-height horizontal ListView — no shrinkWrap, no nested scroll jank.
  // Each card is 180 wide × 310 tall (same as _buildCategoryRow).
  Widget _buildProductList(List<ProductModel> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 310,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: items.length,
        itemExtent: 180.0,
        addRepaintBoundaries: false,
        addAutomaticKeepAlives: true,
        itemBuilder: (context, index) {
          final product = items[index];
          final effectivePrice = product.salePrice ?? product.price;
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ProductCard(
              id: product.id,
              imageUrl: product.images.isNotEmpty ? product.images.first : '',
              name: product.name,
              price: effectivePrice,
              originalPrice: product.salePrice != null ? product.price : null,
              currency: product.currency,
              rating: product.ratingAvg,
              colors: product.colorObjects,
              onTap: () => context.go('/product/${product.id}'),
            ),
          );
        },
      ),
    );
  }
}
