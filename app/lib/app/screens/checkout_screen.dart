import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/providers/data_providers.dart';
import '../../core/services/auth_providers.dart';
import '../../core/models/cart_item_model.dart';
import '../../core/models/order_model.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  // Accepts optional discount passed from CartScreen (promo code applied there)
  final double promoDiscount;
  const CheckoutScreen({super.key, this.promoDiscount = 0.0});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  int _step = 0;
  int _addr = 0, _ship = 0, _pay = 0;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    // ── C3: Auth guard – redirect unauthenticated users to login ──────────
    Future.microtask(() {
      final user = ref.read(authStateProvider).value;
      if (user == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login to proceed to checkout.')),
        );
        context.go('/login');
        return;
      }
      ref.read(analyticsServiceProvider).logEvent('begin_checkout', {});
    });
  }

  final _steps = ['Shipping', 'Payment', 'Review'];
  List<Map<String, dynamic>> _addrs = [];
  final _shipping = [
    {'name': 'Standard', 'time': '3-5 days', 'price': 0.0},
    {'name': 'Express', 'time': '1-2 days', 'price': 10.0},
    {'name': 'Same Day', 'time': 'Today by 10 PM', 'price': 25.0},
  ];
  List<Map<String, dynamic>> _payments = [];

  void _next() => setState(() => _step++);
  void _prev() => setState(() => _step--);

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider).value;
    if (userProfile != null) {
      _addrs = userProfile.addresses;
      _payments = userProfile.paymentMethods;
    }
    if (_addrs.isNotEmpty && _addr >= _addrs.length) {
      _addr = 0;
    }
    if (_payments.isNotEmpty && _pay >= _payments.length) {
      _pay = 0;
    }

    final cartItems = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final discount = widget.promoDiscount;
    final delivery = _shipping[_ship]['price'] as double;
    final total = subtotal > 0
        ? (subtotal - discount + delivery).clamp(0.0, double.infinity)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(children: [
        _header(),
        Expanded(
            child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: _stepContent(cartItems, subtotal, discount, delivery, total),
        )),
        _bottomBar(context, subtotal, discount, delivery, total),
      ]),
    );
  }

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          children: [
            Row(children: [
              IconButton(
                onPressed: _step == 0 ? () => context.pop() : _prev,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
              const Expanded(
                child: Center(
                  child: Text('Checkout',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1A1A))),
                ),
              ),
              const SizedBox(width: 20), // Placeholder to balance
            ]),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _steps.asMap().entries.map((e) {
                final bool isPast = e.key < _step;
                final bool isCurr = e.key == _step;
                return Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPast || isCurr
                              ? AppColors.orange
                              : const Color(0xFFEEEEEE),
                        ),
                        child: Center(
                          child: isPast
                              ? const Icon(Icons.check,
                                  size: 14, color: Colors.white)
                              : Text('${e.key + 1}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isCurr
                                          ? Colors.white
                                          : const Color(0xFFBBBBBB))),
                        ),
                      ),
                      if (e.key < _steps.length - 1)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: isPast
                                ? AppColors.orange
                                : const Color(0xFFEEEEEE),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );

  Widget _stepContent(List<CartItemModel> cartItems, double subtotal,
      double discount, double delivery, double total) {
    if (_step == 0) return _addrStep();
    if (_step == 1) return _payStep();
    return _reviewStep(cartItems, subtotal, discount, delivery, total);
  }

  Widget _addrStep() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Shipping Address',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        const Text('Select where you want your items delivered.',
            style: TextStyle(fontSize: 14, color: AppColors.mutedForeground)),
        const SizedBox(height: 20),
        if (_addrs.isEmpty)
          _emptyState(Icons.location_on_outlined, 'No addresses found')
        else
          ..._addrs.asMap().entries.map((e) => GestureDetector(
                onTap: () => setState(() => _addr = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: _addr == e.key
                            ? AppColors.orange
                            : const Color(0xFFF0F0F0),
                        width: _addr == e.key ? 2 : 1),
                  ),
                  child: Row(children: [
                    Icon(
                        _addr == e.key
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: _addr == e.key
                            ? AppColors.orange
                            : const Color(0xFFCCCCCC)),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(e.value['label'] as String? ?? 'Home',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(e.value['address'] as String? ?? '-',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.mutedForeground)),
                        ])),
                  ]),
                ),
              )),
        const SizedBox(height: 12),
        _actionButton(Icons.add_location_alt_outlined, 'Add New Address',
            () => context.go('/profile')),
      ]);

  Widget _payStep() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Payment Method',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        const Text('Choose your preferred payment method.',
            style: TextStyle(fontSize: 14, color: AppColors.mutedForeground)),
        const SizedBox(height: 20),
        if (_payments.isEmpty)
          _emptyState(Icons.payment_outlined, 'No payment methods found')
        else
          ..._payments.asMap().entries.map((e) => GestureDetector(
                onTap: () => setState(() => _pay = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: _pay == e.key
                            ? AppColors.orange
                            : const Color(0xFFF0F0F0),
                        width: _pay == e.key ? 2 : 1),
                  ),
                  child: Row(children: [
                    Icon(
                        _pay == e.key
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: _pay == e.key
                            ? AppColors.orange
                            : const Color(0xFFCCCCCC)),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(e.value['name'] as String? ?? 'Card',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                            e.value['number'] != null
                                ? '**** **** **** ${e.value['number'].toString().length >= 4 ? e.value['number'].toString().substring(e.value['number'].toString().length - 4) : e.value['number']}'
                                : 'Cash on Delivery',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.mutedForeground),
                          ),
                        ])),
                    if (e.value['type'] == 'visa')
                      const Icon(Icons.credit_card, color: Color(0xFF1A1A1A)),
                  ]),
                ),
              )),
        const SizedBox(height: 12),
        _actionButton(Icons.add_card_rounded, 'Add New Card',
            () => context.go('/profile')),
      ]);

  Widget _reviewStep(List<CartItemModel> cartItems, double subtotal,
          double discount, double delivery, double total) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Review Order',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        const Text('Please check your order details before placing it.',
            style: TextStyle(fontSize: 14, color: AppColors.mutedForeground)),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(
              child: _infoSummaryCard('Shipping',
                  _addrs[_addr]['label'] ?? 'Home', Icons.location_on_rounded)),
          const SizedBox(width: 12),
          Expanded(
              child: _infoSummaryCard('Payment',
                  _payments[_pay]['name'] ?? 'Card', Icons.payment_rounded)),
        ]),
        const SizedBox(height: 32),
        const Text('Order Items',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 16),
        ...cartItems.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF5F5F5)),
              ),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    item.imageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    cacheWidth: 100,
                    cacheHeight: 100,
                    errorBuilder: (_, __, ___) => Container(
                      width: 50,
                      height: 50,
                      color: const Color(0xFFF5F5F5),
                      child: const Icon(Icons.image_not_supported_outlined,
                          size: 20, color: Color(0xFFCCCCCC)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(item.name,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A))),
                      const SizedBox(height: 2),
                      Text(
                          'Size: ${item.selectedSize}  •  Qty: ${item.quantity}',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.mutedForeground)),
                    ])),
                Text('\$${(item.price * item.quantity).toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
            )),
        const SizedBox(height: 24),
        _sumRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
        if (discount > 0)
          _sumRow('Discount', '-\$${discount.toStringAsFixed(2)}', red: true),
        _sumRow('Delivery',
            delivery == 0 ? 'FREE' : '\$${delivery.toStringAsFixed(2)}'),
        const Divider(height: 32, color: Color(0xFFEEEEEE)),
      ]);

  Widget _infoSummaryCard(String title, String value, IconData icon) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 14, color: AppColors.orange),
              const SizedBox(width: 6),
              Text(title,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedForeground)),
            ]),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A)),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      );

  Widget _sumRow(String l, String v, {bool red = false, bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(l,
              style: TextStyle(
                  fontSize: 14,
                  color: red ? Colors.red : AppColors.mutedForeground,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.normal)),
          Text(v,
              style: TextStyle(
                  fontSize: 14,
                  color: red ? Colors.red : AppColors.foreground,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.normal)),
        ]),
      );

  Widget _bottomBar(BuildContext context, double subtotal, double discount,
          double delivery, double total) =>
      Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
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
            onPressed: _isPlacingOrder
                ? null
                : () async {
                    if (_step < _steps.length - 1) {
                      if (_step == 0) {
                        if (_addrs.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Add a shipping address to continue.')),
                          );
                          return;
                        }
                      }
                      if (_step == 1) {
                        if (_payments.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Add a payment method to continue.')),
                          );
                          return;
                        }
                      }
                      _next();
                      return;
                    }

                    final user = ref.read(authStateProvider).value;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Session expired. Please login again.')),
                      );
                      context.go('/login');
                      return;
                    }

                    setState(() => _isPlacingOrder = true);
                    try {
                      final orderId =
                          'LX-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

                      final orderItems = ref
                          .read(cartProvider)
                          .map((c) => OrderItemModel(
                                productId: c.productId,
                                variantId:
                                    '${c.selectedSize}-${c.selectedColor.value}',
                                name: c.name,
                                imageUrl: c.imageUrl,
                                price: c.price,
                                quantity: c.quantity,
                              ))
                          .toList();

                      final order = OrderModel(
                        id: orderId,
                        orderNumber: orderId,
                        userId: user.uid,
                        status: 'processing',
                        paymentStatus: _pay == 1 ? 'unpaid' : 'paid',
                        subtotal: subtotal,
                        discount: discount,
                        shippingFee: delivery,
                        total: total,
                        addressSnapshot: _addrs[_addr],
                        items: orderItems,
                        createdAt: DateTime.now(),
                      );

                      await ref
                          .read(firestoreServiceProvider)
                          .createOrder(order);

                      // ── Push order notification ────────────────────────
                      await ref
                          .read(firestoreServiceProvider)
                          .createNotification(
                        user.uid,
                        title: 'Order Confirmed! 🎉',
                        body:
                            'Order #$orderId • ${order.items.length} items • EGP ${total.toStringAsFixed(2)}',
                        type: 'order',
                        imageUrl: order.items.isNotEmpty
                            ? order.items.first.imageUrl
                            : null,
                        extraData: {
                          'orderId': orderId,
                          'itemsCount': order.items.length,
                          'total': total,
                          'currency': 'EGP',
                          'paymentStatus': order.paymentStatus,
                          if (orderItems.isNotEmpty) ...{
                            'productName': orderItems.first.name,
                            'productImage': orderItems.first.imageUrl,
                          },
                        },
                      );
                      ref.read(analyticsServiceProvider).logEvent('purchase', {
                        'order_id': orderId,
                        'value': total,
                      });

                      ref.read(cartProvider.notifier).clearCart();
                      if (mounted) {
                        final router = GoRouter.of(context);
                        router.go('/order-confirmation/$orderId');
                      }
                    } catch (e) {
                      if (mounted) {
                        final messenger = ScaffoldMessenger.of(context);
                        messenger.showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Failed to place order: ${e.toString()}')),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isPlacingOrder = false);
                    }
                  },
            child: _isPlacingOrder
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.foreground),
                  )
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (_step == 2) const Icon(Icons.lock, size: 18),
                    if (_step == 2) const SizedBox(width: 8),
                    Text(
                      _step == 2
                          ? 'Place Order • \$${total.toStringAsFixed(2)}'
                          : 'Continue',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ]),
          ),
        ),
      );

  Widget _emptyState(IconData icon, String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(children: [
            Icon(icon, size: 48, color: const Color(0xFFEEEEEE)),
            const SizedBox(height: 12),
            Text(msg, style: const TextStyle(color: AppColors.mutedForeground)),
          ]),
        ),
      );

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) =>
      OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: const BorderSide(color: Color(0xFFEEEEEE)),
          foregroundColor: const Color(0xFF1A1A1A),
        ),
      );
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
