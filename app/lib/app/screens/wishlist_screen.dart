import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/providers/data_providers.dart';
import '../../core/models/product_model.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});
  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  String _collection = 'all';
  bool _showCreate = false;
  final _newListCtrl = TextEditingController();

  List<Map<String, Object>> _getCollections(List<ProductModel> products) {
    final womenCount = products.where((p) => p.categoryId == 'women').length;
    final menCount = products.where((p) => p.categoryId == 'men').length;
    final kidsCount = products.where((p) => p.categoryId == 'kids').length;
    final saleCount = products.where((p) => p.salePrice != null).length;

    return [
      {'id': 'all', 'name': 'All Items', 'count': products.length},
      {'id': 'women', 'name': 'Women', 'count': womenCount},
      {'id': 'men', 'name': 'Men', 'count': menCount},
      {'id': 'kids', 'name': 'Kids', 'count': kidsCount},
      {'id': 'sale', 'name': 'Sale Picks', 'count': saleCount},
    ];
  }

  List<ProductModel> _getFilteredProducts(List<ProductModel> products) {
    if (_collection == 'women') {
      return products.where((p) => p.categoryId == 'women').toList();
    } else if (_collection == 'men') {
      return products.where((p) => p.categoryId == 'men').toList();
    } else if (_collection == 'kids') {
      return products.where((p) => p.categoryId == 'kids').toList();
    } else if (_collection == 'sale') {
      return products.where((p) => p.salePrice != null).toList();
    }
    return products;
  }

  @override
  void dispose() {
    _newListCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final wishlistIds = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: productsAsync.when(
        data: (allProducts) {
          final wishlistedProducts =
              allProducts.where((p) => wishlistIds.contains(p.id)).toList();
          final filteredProducts = _getFilteredProducts(wishlistedProducts);
          final collections = _getCollections(wishlistedProducts);

          return Stack(children: [
            Column(children: [
              _header(context, wishlistedProducts.length, collections),
              if (wishlistedProducts.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('Your wishlist is empty',
                        style: TextStyle(color: AppColors.mutedForeground)),
                  ),
                )
              else
                Expanded(
                    child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                  child: Text(
                                      '${filteredProducts.length} items available',
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.mutedForeground))),
                              ElevatedButton.icon(
                                onPressed: () => context.go('/cart'),
                                icon: const Icon(Icons.shopping_cart_outlined,
                                    size: 16),
                                label: const Text('Go to Cart'),
                              ),
                            ]),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredProducts.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.55, // Fixed overflow
                          ),
                          itemBuilder: (context, i) {
                            final p = filteredProducts[i];
                            return ProductCard(
                                id: p.id,
                                imageUrl:
                                    p.images.isNotEmpty ? p.images.first : '',
                                name: p.name,
                                price: p.salePrice ?? p.price,
                                originalPrice:
                                    p.salePrice != null ? p.price : null,
                                rating: p.ratingAvg,
                                currency: p.currency,
                                colors: p.colorObjects,
                                onTap: () => context.go('/product/${p.id}'));
                          },
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF5F0FF),
                                    Color(0xFFFFF0F5)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(children: [
                            const Text('Share Your Style',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            const Text(
                                'Create a shareable wishlist and get feedback from friends',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.mutedForeground),
                                textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {},
                              child: const Text('Generate Share Link'),
                            ),
                          ]),
                        ),
                      ]),
                )),
            ]),
            // Create list modal
            if (_showCreate) _createListModal(context),
          ]);
        },
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.foreground)),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _header(BuildContext context, int totalCount,
          List<Map<String, Object>> collections) =>
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.favorite, color: Colors.red, size: 26),
            const SizedBox(width: 8),
            Text('My Wishlist',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 24, fontWeight: FontWeight.w600)),
            const Spacer(),
            Tooltip(
              message: 'Share wishlist',
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.share_outlined, size: 22),
              ),
            ),
          ]),
          Text('$totalCount items saved',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.mutedForeground)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              ...collections.map((c) => GestureDetector(
                    onTap: () =>
                        setState(() => _collection = c['id'] as String),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                          color: _collection == c['id']
                              ? AppColors.orange
                              : AppColors.muted,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _collection == c['id'] ? [
                            BoxShadow(
                              color: AppColors.orange.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ] : null,
                      ),
                      child: Row(children: [
                        Text(c['name'] as String,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: _collection == c['id'] ? FontWeight.w600 : FontWeight.normal,
                                color: _collection == c['id']
                                    ? Colors.white
                                    : AppColors.foreground)),
                        const SizedBox(width: 4),
                        Text('${c['count']}',
                            style: TextStyle(
                                fontSize: 11,
                                color: _collection == c['id']
                                    ? Colors.white.withOpacity(0.8)
                                    : AppColors.mutedForeground)),
                      ]),
                    ),
                  )),
              GestureDetector(
                onTap: () => setState(() => _showCreate = true),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: AppColors.border, style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Row(children: [
                    Icon(Icons.add, size: 14),
                    SizedBox(width: 4),
                    Text('New List', style: TextStyle(fontSize: 13))
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ]),
      );

  Widget _createListModal(BuildContext context) => GestureDetector(
        onTap: () => setState(() => _showCreate = false),
        child: Container(
          color: Colors.black54,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24))),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Create New List',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      TextField(
                          controller: _newListCtrl,
                          decoration: InputDecoration(
                              hintText: 'List name (e.g., Summer Essentials)',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14))),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(
                            child: OutlinedButton(
                                onPressed: () =>
                                    setState(() => _showCreate = false),
                                style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                child: const Text('Cancel'))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: ElevatedButton(
                                onPressed: () =>
                                    setState(() => _showCreate = false),
                                child: const Text('Create'))),
                      ]),
                    ]),
              ),
            ),
          ),
        ),
      );
}
