import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/models/product_model.dart';
import '../../core/models/cart_item_model.dart';
import '../../core/models/review_model.dart';
import '../../core/providers/data_providers.dart';
import '../../core/services/auth_providers.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  ConsumerState<ProductDetailScreen> createState() => _State();
}

class _State extends ConsumerState<ProductDetailScreen> {
  final _pgCtrl = PageController();
  int _img = 0, _color = 0, _size = 2, _qty = 1;
  bool _descOpen = true;
  bool _loggedView = false;

  int _maxQty(ProductModel product) {
    if (product.stock <= 0) return 0;
    return product.stock.clamp(1, 99);
  }

  @override
  void dispose() {
    _pgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Try to get the product synchronously from the loaded list to avoid loading flickers
    final productsList = ref.watch(productsProvider).value;
    final asyncProduct = ref.watch(productProvider(widget.productId));

    ProductModel? product;
    if (productsList != null) {
      product = productsList.cast<ProductModel?>().firstWhereOrNull(
        (p) => p?.id == widget.productId,
      );
    }
    
    // Fallback to the individual async fetch if it's not in the main list
    product ??= asyncProduct.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: product != null
          ? _buildContent(context, product)
          : asyncProduct.isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.black))
              : const Center(child: Text('Product not found.')),
    );
  }

  Widget _buildContent(BuildContext context, ProductModel product) {
    if (!_loggedView) {
      _loggedView = true;
      Future.microtask(() {
        ref
            .read(analyticsServiceProvider)
            .logEvent('view_item', {'product_id': product.id});
      });
    }

    // H5 Fix: use setState so the UI re-renders when the product's
    // available colors/sizes differ from what was previously selected.
    if (product.colors.isNotEmpty && _color >= product.colors.length) {
      setState(() => _color = 0);
    }
    if (product.sizes.isNotEmpty && _size >= product.sizes.length) {
      setState(() => _size = 0);
    }

    final images =
        product.images.isNotEmpty ? product.images : ['assets/logo.png'];
    final isInWishlist = ref.watch(wishlistProvider).contains(product.id);
    final reviewsAsync = ref.watch(reviewsProvider(product.id));
    final maxQty = _maxQty(product);
    final unitPrice = product.salePrice ?? product.price;

    return Stack(children: [
      CustomScrollView(slivers: [
        SliverToBoxAdapter(child: _gallery(images, isInWishlist, product.id)),
        SliverToBoxAdapter(
            child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Brand badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: const Color(0xFFC74328).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6)),
              child: Text(product.brandId.toUpperCase(),
                  style:
                      const TextStyle(color: Color(0xFFC74328), fontSize: 12)),
            ),
            const SizedBox(height: 10),
            Text(product.name,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 26, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            // Rating row
            Row(children: [
              ...List.generate(
                  5,
                  (_) => const Icon(Icons.star,
                      size: 14, color: Color(0xFFFFC107))),
              const SizedBox(width: 6),
              Text(product.ratingAvg.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
              Text('(${product.ratingCount} reviews)',
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                      decoration: TextDecoration.underline)),
            ]),
            const SizedBox(height: 14),
            // Price
            Row(children: [
              Text(
                '${product.currency} ${unitPrice.toStringAsFixed(2)}',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 26, fontWeight: FontWeight.w600),
              ),
              if (product.salePrice != null) ...[
                const SizedBox(width: 10),
                Text('${product.currency} ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.mutedForeground,
                        decoration: TextDecoration.lineThrough)),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                  ),
                  child: const Text('SALE',
                      style: TextStyle(
                          color: AppColors.foreground,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ]),
            const SizedBox(height: 20),
            // Color
            if (product.colors.isNotEmpty) _colorSel(product),
            const SizedBox(height: 20),
            // Size
            if (product.sizes.isNotEmpty) _sizeSel(context, product),
            const SizedBox(height: 20),
            _qtySel(maxQty, unitPrice, product.currency),
            const SizedBox(height: 32),
            // Description
            _descSection(product),
            const SizedBox(height: 24),
            // AI Virtual Try-On button
            _tryItOnButton(product),
            const SizedBox(height: 24),
            // Reviews header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reviews (${product.ratingCount})',
                    style:
                        const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                TextButton.icon(
                  onPressed: () => _showReviewDialog(context, product),
                  icon: const Icon(Icons.rate_review_outlined, size: 18, color: AppColors.orange),
                  label: const Text('Write a Review', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            reviewsAsync.when(
              data: (reviews) {
                if (reviews.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No reviews yet. Be the first to review!',
                        style: TextStyle(color: AppColors.mutedForeground)),
                  );
                }
                return Column(
                  children: reviews.map((r) => _reviewCard(r)).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Text('Error loading reviews: $e'),
            ),
          ]),
        )),
      ]),
      // Bottom bar
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.border))),
          child: Row(children: [
            Expanded(
                child: OutlinedButton(
              onPressed: () {
                ref.read(wishlistProvider.notifier).toggleWishlist(product.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isInWishlist
                        ? 'Removed from Wishlist'
                        : 'Added to Wishlist!'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.foreground,
                backgroundColor: isInWishlist ? AppColors.secondary : Colors.transparent,
                side: BorderSide(
                    color: AppColors.foreground,
                    width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isInWishlist ? Icons.favorite : Icons.favorite_border,
                      size: 18),
                  const SizedBox(width: 8),
                  Text(isInWishlist ? 'Wishlisted' : 'Add to Wishlist'),
                ],
              ),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: ElevatedButton(
              onPressed: () async {
                if (product.stock <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Out of stock'),
                        duration: Duration(seconds: 2)),
                  );
                  return;
                }
                final safeQty = _qty.clamp(1, maxQty);
                final cartItem = CartItemModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  productId: product.id,
                  name: product.name,
                  brand: product.brandId,
                  imageUrl: images.first,
                  price: unitPrice,
                  quantity: safeQty,
                  selectedColor: product.colors.isNotEmpty
                      ? product.colorObjects[_color]
                      : Colors.transparent,
                  selectedSize:
                      product.sizes.isNotEmpty ? product.sizes[_size] : '',
                );
                final success = await ref
                    .read(cartProvider.notifier)
                    .addToCart(cartItem, stock: product.stock);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            success ? 'Added to Cart!' : 'Not enough stock!'),
                        duration: const Duration(seconds: 2)),
                  );
                }
              },
              child: const Text('Add to Cart'),
            )),
          ]),
        ),
      ),
    ]);
  }

  Widget _gallery(List<String> images, bool isInWishlist, String productId) =>
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.60,
        child: Stack(children: [
          PageView.builder(
            controller: _pgCtrl,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _img = i),
            itemBuilder: (_, i) {
              final image = images[i];
              final imgWidget = Image.asset(
                image, 
                fit: BoxFit.cover, 
                cacheWidth: 800, 
                cacheHeight: 1200,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.muted,
                  child: const Icon(Icons.image_not_supported_outlined,
                      color: AppColors.mutedForeground),
                ),
              );

              // Only the first image participates in the Hero transition to match the card
              if (i == 0) {
                return Hero(
                  tag: 'product_image_$productId',
                  child: imgWidget,
                );
              }
              return imgWidget;
            },
          ),
          // ── Back Button ────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: GestureDetector(
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.background.withOpacity(0.92),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: Color(0xFF111111),
                ),
              ),
            ),
          ),
          // ── Wishlist Button ────────────────────────────────────
          Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 16,
              child: GestureDetector(
                onTap: () => ref
                    .read(wishlistProvider.notifier)
                    .toggleWishlist(productId),
                child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: isInWishlist
                            ? AppColors.secondary
                            : AppColors.background.withOpacity(0.9),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                        isInWishlist ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: AppColors.foreground)),
              )),
          // ── Dot indicators ─────────────────────────────────────
          Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    images.length,
                    (i) => GestureDetector(
                          onTap: () => _pgCtrl.animateToPage(i,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut),
                          child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _img == i ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color:
                                      _img == i ? Colors.black : Colors.black26,
                                  borderRadius: BorderRadius.circular(8))),
                        )),
              )),
        ]),
      );

  Widget _colorSel(ProductModel product) {
    final colors = product.colorObjects;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Color',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      const SizedBox(height: 10),
      Row(
          children: List.generate(colors.length, (i) {
        final sel = _color == i;
        return GestureDetector(
          onTap: () => setState(() => _color = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: sel ? 50 : 44,
            height: sel ? 50 : 44,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors[i],
                border: Border.all(
                    color: sel ? AppColors.foreground : AppColors.border,
                    width: sel ? 3 : 1)),
            child: sel
                ? Icon(Icons.check,
                    size: 16,
                    color: colors[i].computeLuminance() > 0.5
                        ? Colors.black
                        : AppColors.background)
                : null,
          ),
        );
      })),
    ]);
  }

  Widget _sizeSel(BuildContext context, ProductModel product) {
    final sizes = product.sizes;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Size: ${sizes.isNotEmpty ? sizes[_size] : ''}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        GestureDetector(
          onTap: () => context.go('/ai-size-finder'),
          child: const Text(
            'Find My Size',
            style: TextStyle(fontSize: 13, color: AppColors.orange),
          ),
        ),
      ]),
      const SizedBox(height: 10),
      Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(sizes.length, (i) {
            final sel = _size == i;
            return GestureDetector(
              onTap: () => setState(() => _size = i),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                    color: sel ? AppColors.foreground : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: sel ? AppColors.foreground : AppColors.border)),
                child: Text(sizes[i],
                    style: TextStyle(
                        fontSize: 13,
                        color:
                            sel ? AppColors.background : AppColors.foreground)),
              ),
            );
          })),
    ]);
  }

  Widget _qtySel(int maxQty, double unitPrice, String currency) {
    final canDecrease = _qty > 1;
    final canIncrease = maxQty == 0 ? false : _qty < maxQty;
    final total = unitPrice * _qty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quantity',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
                letterSpacing: 0.2,
              ),
            ),
            if (maxQty > 0)
              Text(
                'Available: $maxQty',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedForeground),
              )
            else
              const Text(
                'Out of stock',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.destructive),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Quantity Selector Container
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Row(
                children: [
                  _qBtn(Icons.remove_rounded,
                      () => setState(() => _qty = (_qty - 1).clamp(1, 99)),
                      enabled: canDecrease),
                  Container(
                    width: 1,
                    height: 24,
                    color: const Color(0xFFEEEEEE),
                  ),
                  SizedBox(
                    width: 45,
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A1A),
                        ),
                        child: Text('$_qty'),
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 24,
                    color: const Color(0xFFEEEEEE),
                  ),
                  _qBtn(Icons.add_rounded, () => setState(() => _qty++),
                      enabled: canIncrease),
                ],
              ),
            ),
            const Spacer(),
            // Total Price Display
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Total Price',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedForeground,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    '$currency ${total.toStringAsFixed(2)}',
                    key: ValueKey('total_$total'),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _qBtn(IconData ic, VoidCallback fn, {bool enabled = true}) =>
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? fn : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 44,
            height: 44,
            child: Icon(
              ic,
              size: 20,
              color: enabled
                  ? const Color(0xFF1A1A1A)
                  : const Color(0xFFCCCCCC),
            ),
          ),
        ),
      );

  Widget _descSection(ProductModel product) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          onTap: () => setState(() => _descOpen = !_descOpen),
          child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Color(0xFFEEEEEE)),
                      bottom: BorderSide(color: Color(0xFFEEEEEE)))),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Product Description',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                    AnimatedRotation(
                        turns: _descOpen ? 0.25 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(Icons.add_rounded, color: Color(0xFF1A1A1A))),
                  ])),
        ),
        if (_descOpen)
          AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _descOpen ? 1 : 0,
            child: Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFBFBFB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.description,
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xFF444444),
                          height: 1.7)),
                  const SizedBox(height: 20),
                  _specRow(Icons.inventory_2_outlined, 'Material', product.material ?? "Premium Cotton"),
                  _specRow(Icons.wash_outlined, 'Care', 'Machine wash cold, delicate cycle'),
                  _specRow(Icons.straighten_outlined, 'Fit', 'Tailored fit, true to size'),
                ],
              ),
            ),
          ),
      ]);

  Widget _tryItOnButton(ProductModel product) {
    return GestureDetector(
      onTap: () => context.go('/virtual-tryon/${product.id}'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A1A1A), Color(0xFF333333)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFFFD700), size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Try It On ✨',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'AI-powered fit & style analysis',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.6),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_rounded,
                color: Colors.white.withOpacity(0.6), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _specRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Icon(icon, size: 16, color: AppColors.orange),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground, fontWeight: FontWeight.w500)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
          ],
        ),
      ],
    ),
  );

  void _showReviewDialog(BuildContext context, ProductModel product) {
    final user = ref.read(authStateProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to write a review.')));
      return;
    }

    int rating = 5;
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Write a Review',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'How was your experience?',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 24),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) => GestureDetector(
                      onTap: () => setDialogState(() => rating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: const Color(0xFFFFC107),
                          size: 36,
                        ),
                      ),
                    )),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: ctrl,
                  maxLines: 4,
                  minLines: 3,
                  style: const TextStyle(color: Colors.black87, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Share your detailed experience...',
                    hintStyle: const TextStyle(color: AppColors.mutedForeground),
                    filled: true,
                    fillColor: const Color(0xFFF9F9F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 28),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[600],
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final review = ReviewModel(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          productId: product.id,
                          userId: user.uid,
                          userName: user.displayName ?? 'Luxe Customer',
                          userAvatar: user.photoURL ?? 'https://ui-avatars.com/api/?name=${user.displayName ?? "L"}',
                          rating: rating,
                          comment: ctrl.text,
                          createdAt: DateTime.now(),
                        );
                        await ref.read(firestoreServiceProvider).addReview(review);
                        if (mounted) Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Review submitted!')));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reviewCard(ReviewModel review) {
    final diff = DateTime.now().difference(review.createdAt);
    String dateStr = diff.inDays > 0 ? '${diff.inDays}d ago' : diff.inHours > 0 ? '${diff.inHours}h ago' : 'Just now';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFBFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Container(
                      width: 36,
                      height: 36,
                      color: AppColors.orange.withOpacity(0.1),
                      child: Image.network(
                        review.userAvatar,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: AppColors.orange, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.userName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1A1A1A))),
                      Row(children: [
                        ...List.generate(5, (i) => Icon(
                          i < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 14, color: const Color(0xFFFFC107))),
                      ]),
                    ],
                  ),
                ],
              ),
              Text(dateStr, style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
            ],
          ),
          const SizedBox(height: 12),
          Text(review.comment,
              style: GoogleFonts.inter(
                  fontSize: 13, color: const Color(0xFF555555), height: 1.6)),
        ],
      ),
    );
  }
}
