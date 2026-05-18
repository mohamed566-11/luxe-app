import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/providers/data_providers.dart';
import '../../core/models/order_model.dart';
import 'package:intl/intl.dart';

class OrderConfirmationScreen extends ConsumerWidget {
  final String orderId;
  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, order)),
              SliverToBoxAdapter(child: _buildTracking(context, order)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, OrderModel order) {
    final colors = Theme.of(context).colorScheme;
    final formatter = NumberFormat.currency(symbol: 'EGP ', decimalDigits: 2);
    final deliveryDate = order.createdAt.add(const Duration(days: 3));
    final dateStr = DateFormat('EEEE, MMM d').format(deliveryDate);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade50, Colors.teal.shade50],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
              ],
            ),
            child:
                const Icon(Icons.check_circle, color: Colors.green, size: 50),
          ),
          const SizedBox(height: 24),
          Text('Order Placed!',
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.black, // Force contrast on light gradient
              )),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 2)
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Order #', style: TextStyle(color: Colors.black54)),
                Text(order.id.substring(0, 8),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.black)),
                const SizedBox(width: 8),
                const Icon(Icons.copy, size: 14, color: Colors.black54),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style:
                  const TextStyle(color: Colors.black54, fontFamily: 'Inter'),
              children: [
                const TextSpan(text: 'Estimated delivery: '),
                TextSpan(
                    text: dateStr,
                    style: const TextStyle(
                        color: Colors.black, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (order.items.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                order.items.length > 3 ? 3 : order.items.length,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _orderItemImage(order.items[i].imageUrl),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              style:
                  const TextStyle(color: Colors.black54, fontFamily: 'Inter'),
              children: [
                const TextSpan(text: 'Total: '),
                TextSpan(
                  text: formatter.format(order.total),
                  style: const TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Track Order'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.go('/home'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTracking(BuildContext context, OrderModel order) {
    final colors = Theme.of(context).colorScheme;
    final timeStr = DateFormat('h:mm a').format(order.createdAt);

    final statusList = [
      {
        'status': 'Order Placed',
        'time': 'Today, $timeStr',
        'state': 'done',
        'icon': Icons.check_circle
      },
      {
        'status': 'Payment Confirmed',
        'time': 'Today, $timeStr',
        'state': 'done',
        'icon': Icons.check_circle
      },
      {
        'status': 'Preparing Your Order',
        'time': '',
        'state': 'active',
        'icon': Icons.inventory_2
      },
      {
        'status': 'Shipped',
        'time': '',
        'state': 'pending',
        'icon': Icons.local_shipping
      },
      {
        'status': 'Out for Delivery',
        'time': '',
        'state': 'pending',
        'icon': Icons.directions_car
      },
      {
        'status': 'Delivered',
        'time': '',
        'state': 'pending',
        'icon': Icons.home
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order Status',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface)),
          const SizedBox(height: 24),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: statusList.length,
            itemBuilder: (context, i) {
              final s = statusList[i];
              final isDone = s['state'] == 'done';
              final isActive = s['state'] == 'active';

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDone
                              ? Colors.green
                              : isActive
                                  ? const Color(0xFFC74328)
                                  : Theme.of(context).dividerColor,
                          shape: BoxShape.circle,
                        ),
                        child: isDone
                            ? const Icon(Icons.check_circle,
                                color: AppColors.primaryForeground, size: 20)
                            : Icon(s['icon'] as IconData,
                                color: isActive
                                    ? AppColors.primaryForeground
                                    : AppColors.mutedForeground,
                                size: 20),
                      ),
                      if (i < statusList.length - 1)
                        Container(
                            width: 2,
                            height: 40,
                            color: isDone
                                ? Colors.green
                                : Theme.of(context).dividerColor),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s['status'] as String,
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: colors.onSurface)),
                          if ((s['time'] as String).isNotEmpty)
                            Text(s['time'] as String,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurface.withOpacity(0.6))),
                          if (isActive)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: List.generate(
                                    3,
                                    (i) => Container(
                                        margin: const EdgeInsets.only(right: 4),
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                            color: Color(0xFFC74328),
                                            shape: BoxShape.circle))),
                              ),
                            ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: colors.secondary,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Package Details',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: colors.onSurface)),
                const SizedBox(height: 16),
                ...order.items.map((item) => _pkgRow(
                    item.name,
                    item.variantId.isNotEmpty ? item.variantId : 'OS',
                    item.quantity,
                    colors)),
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(
                        color: Theme.of(context).dividerColor, height: 1)),
                Text(
                    '📍 Delivering to: ${order.addressSnapshot['address'] ?? '123 Main St, Cairo, Egypt'}',
                    style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurface.withOpacity(0.6))),
                const SizedBox(height: 4),
                Text(
                    '📞 Contact: ${order.addressSnapshot['phone'] ?? '+20 123 456 7890'}',
                    style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurface.withOpacity(0.6))),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Icon(Icons.headset_mic_outlined,
                    size: 32, color: Colors.blue.shade600),
                const SizedBox(height: 12),
                const Text('Need Help?',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.black)),
                const SizedBox(height: 4),
                const Text('Our customer service team is here to help',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Contact Support'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Text('View Invoice'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/home'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onSurface,
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Text('Return to Home'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pkgRow(String name, String size, int qty, ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                        fontSize: 13, color: colors.onSurface.withOpacity(0.7)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(' (Size: $size)',
                    style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurface.withOpacity(0.6))),
              ],
            ),
          ),
          Text('×$qty',
              style: TextStyle(fontSize: 13, color: colors.onSurface)),
        ],
      ),
    );
  }

  Widget _orderItemImage(String imageUrl) {
    const double size = 50;
    if (imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image_not_supported_outlined,
            size: 16, color: Colors.grey),
      );
    }

    // All product images are local assets
    return Image.asset(
      imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: 100,
      cacheHeight: 100,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image_not_supported_outlined,
            size: 16, color: Colors.grey),
      ),
    );

    return Image.asset(
      imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image_not_supported_outlined,
            size: 16, color: Colors.grey),
      ),
    );
  }
}
