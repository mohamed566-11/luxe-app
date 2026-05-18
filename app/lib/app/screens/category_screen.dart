import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../data/mock_data.dart';
import '../widgets/product_card.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryId;
  const CategoryScreen({super.key, required this.categoryId});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool _isGrid = true;
  String _sort = 'Recommended';

  final _sortOptions = [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Newest',
    'Highest Rated',
  ];

  final _activeFilters = ['Size: M', 'Color: Black', 'Price: \$0–\$500'];

  @override
  Widget build(BuildContext context) {
    final title =
        widget.categoryId[0].toUpperCase() + widget.categoryId.substring(1);
    final productCount = products.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: GoogleFonts.playfairDisplay(
                                    fontSize: 26, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('$productCount Products',
                                style: const TextStyle(
                                    color: AppColors.mutedForeground,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Active filter chips
                  if (_activeFilters.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._activeFilters.map((f) => _filterChip(f)),
                        GestureDetector(
                          onTap: () => setState(() => _activeFilters.clear()),
                          child: const Text('Clear All',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mutedForeground,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),

                  // Sort + view toggle row
                  Row(
                    children: [
                      const Text('Sort by: ',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.mutedForeground)),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sort,
                          isDense: true,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.foreground),
                          items: _sortOptions
                              .map((o) =>
                                  DropdownMenuItem(value: o, child: Text(o)))
                              .toList(),
                          onChanged: (v) => setState(() => _sort = v!),
                        ),
                      ),
                      const Spacer(),
                      _viewBtn(Icons.grid_view, true),
                      const SizedBox(width: 6),
                      _viewBtn(Icons.view_list, false),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── Product Grid ─────────────────────────────────────────
          _isGrid ? _buildProductGridSliver() : _buildProductListSliver(),

          // ── Load More ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.foreground,
                  side: const BorderSide(color: AppColors.foreground, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Load More Products'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.foreground)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => setState(() => _activeFilters.remove(label)),
            child: const Icon(Icons.close,
                size: 14, color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }

  Widget _viewBtn(IconData icon, bool grid) {
    final active = _isGrid == grid;
    return GestureDetector(
      onTap: () => setState(() => _isGrid = grid),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: active ? AppColors.foreground : AppColors.secondary,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon,
            size: 18,
            color: active ? AppColors.background : AppColors.foreground),
      ),
    );
  }

  SliverPadding _buildProductGridSliver() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final p = products[index % products.length];
            return ProductCard(
              id: p.id,
              imageUrl: p.imageUrl,
              name: p.name,
              price: p.price,
              originalPrice: p.originalPrice,
              rating: p.rating,
              colors: p.colors,
              onTap: () => context.go('/product/${p.id}'),
            );
          },
          childCount: products.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.48,
        ),
      ),
    );
  }

  SliverPadding _buildProductListSliver() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final p = products[index % products.length];
            return _productListItem(p);
          },
          childCount: products.length,
        ),
      ),
    );
  }

  Widget _productListItem(dynamic p) {
    return GestureDetector(
      onTap: () => context.go('/product/${p.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                p.imageUrl,
                width: 88,
                height: 110,
                fit: BoxFit.cover,
                cacheWidth: 176, // 88 * 2 for high DPI
                cacheHeight: 220,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\$${p.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.foreground),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 12, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        p.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
