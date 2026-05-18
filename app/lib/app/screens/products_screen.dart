import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/category_model.dart';
import '../../core/models/product_model.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  final bool featuredOnly;

  const ProductsScreen({super.key, this.featuredOnly = false});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String _categoryId = 'all';
  String _sort = 'Recommended';

  final _sortOptions = const [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Highest Rated',
    'Name: A-Z',
  ];

  List<ProductModel> _applyFilters(List<ProductModel> products) {
    var out = products;

    if (_categoryId != 'all') {
      out = out.where((p) => p.categoryId == _categoryId).toList();
    }

    int cmpPrice(ProductModel a, ProductModel b) {
      final ap = a.salePrice ?? a.price;
      final bp = b.salePrice ?? b.price;
      return ap.compareTo(bp);
    }

    switch (_sort) {
      case 'Price: Low to High':
        out.sort(cmpPrice);
        break;
      case 'Price: High to Low':
        out.sort((a, b) => cmpPrice(b, a));
        break;
      case 'Highest Rated':
        out.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
        break;
      case 'Name: A-Z':
        out.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case 'Recommended':
      default:
        break;
    }

    return out;
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = widget.featuredOnly
        ? ref.watch(featuredProductsProvider)
        : ref.watch(productsProvider);

    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.featuredOnly ? 'Featured' : 'Shop',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sort,
                          isDense: true,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.foreground,
                          ),
                          items: _sortOptions
                              .map((o) =>
                                  DropdownMenuItem(value: o, child: Text(o)))
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _sort = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  categoriesAsync.when(
                    data: (cats) => _categoryChips(cats),
                    loading: () => const SizedBox(
                      height: 36,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (e, st) => Text('Error: $e'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          productsAsync.when(
            data: (products) {
              final filtered = _applyFilters([...products]);

              if (filtered.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 40, 20, 40),
                    child: Center(
                      child: Text(
                        'No products found.',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final p = filtered[index];
                      final effectivePrice = p.salePrice ?? p.price;
                      return ProductCard(
                        id: p.id,
                        imageUrl: p.images.isNotEmpty ? p.images.first : '',
                        name: p.name,
                        price: effectivePrice,
                        originalPrice: p.salePrice != null ? p.price : null,
                        currency: p.currency,
                        rating: p.ratingAvg,
                        colors: p.colorObjects,
                        onTap: () => context.go('/product/${p.id}'),
                      );
                    },
                    childCount: filtered.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.48,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.foreground),
                ),
              ),
            ),
            error: (e, st) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Error: $e'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChips(List<CategoryModel> cats) {
    final items = <Map<String, String>>[
      {'id': 'all', 'name': 'All'},
      ...cats.map((c) => {'id': c.id, 'name': c.name}),
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final item = items[i];
          final id = item['id']!;
          final active = _categoryId == id;

          return GestureDetector(
            onTap: () => setState(() => _categoryId = id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.foreground : AppColors.muted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item['name']!,
                style: TextStyle(
                  fontSize: 13,
                  color: active ? AppColors.background : AppColors.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
