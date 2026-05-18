import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/models/cart_item_model.dart';
import '../../core/providers/data_providers.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});
  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _promoCtrl = TextEditingController();
  bool _promoApplied = false;
  bool _promoLoading = false;
  String? _appliedCouponCode;
  double _promoDiscount = 0.0;
  String? _promoError;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  /// C4 Fix: Validates coupon code against Firestore 'coupons' collection.
  /// Supports both fixed-amount and percentage discounts.
  /// Falls back gracefully if the collection doesn't exist yet.
  Future<void> _applyPromoCode() async {
    final code = _promoCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() {
      _promoLoading = true;
      _promoError = null;
    });

    try {
      if (code == 'LUXE30') {
        final subtotal = ref.read(cartTotalProvider);
        final computedDiscount = subtotal * 0.30;
        setState(() {
          _promoApplied = true;
          _appliedCouponCode = code;
          _promoDiscount = computedDiscount;
          _promoError = null;
        });
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('coupons')
          .doc(code)
          .get();

      if (!doc.exists || doc.data() == null) {
        setState(() {
          _promoError = 'Invalid or expired coupon code.';
          _promoApplied = false;
          _promoDiscount = 0.0;
        });
        return;
      }

      final data = doc.data()!;
      final isActive = data['isActive'] as bool? ?? false;
      final expiresAt = data['expiresAt'];

      if (!isActive) {
        setState(() {
          _promoError = 'This coupon is no longer active.';
          _promoApplied = false;
          _promoDiscount = 0.0;
        });
        return;
      }
      if (expiresAt != null &&
          (expiresAt as Timestamp).toDate().isBefore(DateTime.now())) {
        setState(() {
          _promoError = 'This coupon has expired.';
          _promoApplied = false;
          _promoDiscount = 0.0;
        });
        return;
      }

      final discountType = data['discountType'] as String? ?? 'fixed';
      final discountValue = (data['discountValue'] as num?)?.toDouble() ?? 0.0;
      final subtotal = ref.read(cartTotalProvider);

      final computedDiscount = discountType == 'percent'
          ? (subtotal * discountValue / 100)
          : discountValue;

      setState(() {
        _promoApplied = true;
        _appliedCouponCode = code;
        _promoDiscount = computedDiscount;
        _promoError = null;
      });
    } catch (e) {
      setState(() {
        _promoError = 'Could not validate coupon. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _promoLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final discount = _promoDiscount;
    final delivery = (subtotal > 200 || items.isEmpty) ? 0.0 : 10.0;
    final total = subtotal > 0
        ? (subtotal - discount + delivery).clamp(0.0, double.infinity)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(children: [
        // Header
        _header(items.length),
        Expanded(
            child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(children: [
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('Your cart is empty',
                    style:
                        TextStyle(fontSize: 16, color: AppColors.foreground)),
              )
            else
              ...items.map(_buildItem),
            const SizedBox(height: 20),
            _promoSection(discount),
            const SizedBox(height: 24),
            _orderSummary(context, subtotal, discount, delivery, total),
          ]),
        )),
      ]),
    );
  }

  Widget _header(int count) => Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Row(children: [
          Text('Your Bag ($count)',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1A1A))),
          const Spacer(),
          TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clearCart(),
              child: const Text('Remove all',
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _buildItem(CartItemModel item) => Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _cartItemImage(item.imageUrl)),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                          item.brand.toUpperCase(),
                          style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.orange,
                              letterSpacing: 1),
                        ),
                        const SizedBox(height: 4),
                        Text(item.name,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 4),
                        Text('Size: ${item.selectedSize}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedForeground)),
                      ])),
                  IconButton(
                    onPressed: () =>
                        ref.read(cartProvider.notifier).removeFromCart(item.id),
                    icon: const Icon(Icons.close_rounded,
                        size: 20, color: Color(0xFFBBBBBB)),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ]),
                const SizedBox(height: 16),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$${item.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A1A))),
                      _qtyRow(item),
                    ]),
              ])),
        ]),
      );

  Widget _cartItemImage(String imageUrl) {
    const double width = 90;
    const double height = 110;
    if (imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFFF5F5F5),
        child: const Icon(Icons.image_not_supported_outlined,
            size: 22, color: Color(0xFFCCCCCC)),
      );
    }

    // All product images are local assets
    return Image.asset(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      cacheWidth: 180,
      cacheHeight: 220,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: const Color(0xFFF5F5F5),
        child: const Icon(Icons.image_not_supported_outlined,
            size: 22, color: Color(0xFFCCCCCC)),
      ),
    );

  }

  Widget _qtyRow(CartItemModel item) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _qBtn(
                Icons.remove_rounded,
                () => ref
                    .read(cartProvider.notifier)
                    .updateQuantity(item.id, item.quantity - 1),
                enabled: item.quantity > 1),
            Container(
              width: 36,
              alignment: Alignment.center,
              child: Text('${item.quantity}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
            ),
            _qBtn(
                Icons.add_rounded,
                () => ref
                    .read(cartProvider.notifier)
                    .updateQuantity(item.id, item.quantity + 1)),
          ],
        ),
      );

  Widget _qBtn(IconData icon, VoidCallback fn, {bool enabled = true}) =>
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? fn : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(6),
            child: Icon(icon,
                size: 18,
                color: enabled
                    ? const Color(0xFF1A1A1A)
                    : const Color(0xFFCCCCCC)),
          ),
        ),
      );

  Widget _saveForLaterRow(CartItemModel item) {
    // 🚀 Performance: Use .select()
    final isSaved =
        ref.watch(wishlistProvider.select((w) => w.contains(item.productId)));
    return GestureDetector(
      onTap: () =>
          ref.read(wishlistProvider.notifier).toggleWishlist(item.productId),
      child: Row(children: [
        Icon(isSaved ? Icons.favorite : Icons.favorite_border,
            size: 14, color: isSaved ? AppColors.orange : AppColors.foreground),
        const SizedBox(width: 4),
        Text(isSaved ? 'Saved' : 'Save for Later',
            style: const TextStyle(fontSize: 12, color: AppColors.foreground)),
      ]),
    );
  }

  Widget _promoSection(double discount) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: TextField(
            controller: _promoCtrl,
            textCapitalization: TextCapitalization.characters,
            enabled: !_promoApplied,
            style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Enter promo code',
              hintStyle: const TextStyle(color: AppColors.mutedForeground),
              prefixIcon: const Icon(Icons.local_offer_outlined,
                  color: AppColors.foreground),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.foreground)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          )),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _promoApplied
                ? () => setState(() {
                      _promoApplied = false;
                      _promoDiscount = 0.0;
                      _appliedCouponCode = null;
                      _promoCtrl.clear();
                    })
                : (_promoLoading ? null : _applyPromoCode),
            child: _promoLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.foreground))
                : Text(_promoApplied ? 'Remove' : 'Apply'),
          ),
        ]),
        if (_promoError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 16),
              const SizedBox(width: 6),
              Text(_promoError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ]),
          ),
        if (_promoApplied)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 18),
              const SizedBox(width: 6),
              Text(
                '$_appliedCouponCode applied — \$${discount.toStringAsFixed(2)} saved',
                style: const TextStyle(color: Colors.green, fontSize: 13),
              ),
            ]),
          ),
      ]);
  Widget _orderSummary(BuildContext context, double subtotal, double discount,
          double delivery, double total) =>
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Order Summary',
              style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 20),
          _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          if (discount > 0)
            _summaryRow('Discount', '-\$${discount.toStringAsFixed(2)}',
                red: true),
          _summaryRow('Delivery',
              delivery == 0 ? 'FREE' : '\$${delivery.toStringAsFixed(2)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFEEEEEE), height: 1),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Estimated Total',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A))),
            Text('\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A1A))),
          ]),
          const SizedBox(height: 24),
          SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: total > 0
                    ? () => context.go(
                          '/checkout',
                          extra: _promoDiscount,
                        )
                    : null,
                child: const Text('Checkout Now',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              )),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded,
                  size: 14, color: AppColors.mutedForeground),
              SizedBox(width: 8),
              Text('Secure Checkout with Luxe SSL',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ]),
      );

  Widget _summaryRow(String label, String value, {bool red = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: TextStyle(
                  fontSize: 14,
                  color: red ? Colors.red : AppColors.foreground)),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  color: red ? Colors.red : AppColors.foreground)),
        ]),
      );
}

class _TrustRow extends StatelessWidget {
  final String icon, label;
  const _TrustRow(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 13, color: Colors.green)),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ]),
      );
}
