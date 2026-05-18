import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/models/notification_model.dart';
import '../../core/providers/data_providers.dart';
import '../../core/services/auth_providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String _filter = 'All';

  static const _tabs = [
    ('All', null),
    ('Orders', 'order'),
    ('Offers', 'offer'),
    ('Price Drops', 'price-drop'),
    ('Style Tips', 'style'),
    ('New Arrivals', 'new-arrival'),
  ];

  // Static styles
  static final _titleStyle = GoogleFonts.cinzel(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 3,
    color: const Color(0xFF111111),
  );

  static final _tabActiveStyle = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static final _tabInactiveStyle = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF666666),
    letterSpacing: 0.3,
  );

  @override
  Widget build(BuildContext context) {
    final notifsAsync = ref.watch(notificationsProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(notifsAsync.valueOrNull, user?.uid),
      body: notifsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF111111)),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: GoogleFonts.inter(color: const Color(0xFF888888))),
        ),
        data: (notifs) => _buildBody(notifs, user?.uid),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      List<NotificationModel>? notifs, String? uid) {
    final unread = notifs?.where((n) => !n.isRead).length ?? 0;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF111111), size: 18),
        onPressed: () => context.go('/home'),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOTIFICATIONS', style: _titleStyle),
          if (unread > 0)
            Text(
              '$unread unread',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: const Color(0xFF888888),
                letterSpacing: 0.3,
              ),
            ),
        ],
      ),
      actions: [
        if (uid != null && (notifs?.any((n) => !n.isRead) ?? false))
          TextButton(
            onPressed: () {
              ref
                  .read(firestoreServiceProvider)
                  .markAllNotificationsAsRead(uid);
            },
            child: Text(
              'Clear all',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF111111),
              ),
            ),
          ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFEEEEEE)),
      ),
    );
  }

  Widget _buildBody(List<NotificationModel> notifs, String? uid) {
    final filtered = _filter == 'All'
        ? notifs
        : notifs.where((n) {
            final type = _tabs
                .firstWhere((t) => t.$1 == _filter, orElse: () => ('All', null))
                .$2;
            return n.type == type;
          }).toList();

    return Column(
      children: [
        // ── Filter Tabs ─────────────────────────────────────────────
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: _tabs.length,
            itemBuilder: (context, i) {
              final tab = _tabs[i].$1;
              final isActive = _filter == tab;
              return GestureDetector(
                onTap: () => setState(() => _filter = tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF111111)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tab,
                    style: isActive ? _tabActiveStyle : _tabInactiveStyle,
                  ),
                ),
              );
            },
          ),
        ),

        // ── List ─────────────────────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final isLast = i == filtered.length - 1;
                    return Column(
                      children: [
                        _buildNotifItem(filtered[i], uid),
                        if (!isLast)
                          const Divider(
                              height: 1, color: Color(0xFFF0F0F0), indent: 72),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildNotifItem(NotificationModel n, String? uid) {
    final (iconData, iconColor, bgColor) = _getIconStyle(n.type);
    final extra = n.extraData ?? {};
    final orderProductName = (extra['productName'] as String?)?.trim() ?? '';
    final orderProductImage = (extra['productImage'] as String?)?.trim() ?? '';
    final orderOrderId = (extra['orderId'] as String?)?.trim() ?? '';
    final orderItemsCount = (extra['itemsCount'] as num?)?.toInt();
    final orderTotal = (extra['total'] as num?)?.toDouble();
    final orderCurrency = (extra['currency'] as String?)?.trim() ?? 'EGP';

    return GestureDetector(
      onTap: () {
        if (uid != null && !n.isRead) {
          ref.read(firestoreServiceProvider).markNotificationAsRead(uid, n.id);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: n.isRead ? Colors.white : const Color(0xFFFAFAFA),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          n.title,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight:
                                n.isRead ? FontWeight.w400 : FontWeight.w600,
                            color: const Color(0xFF111111),
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Unread dot
                      if (!n.isRead)
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF111111),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF888888),
                      height: 1.5,
                    ),
                  ),
                  if (n.type == 'order' &&
                      (orderProductName.isNotEmpty ||
                          orderProductImage.isNotEmpty)) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _notificationImage(orderProductImage.isNotEmpty
                              ? orderProductImage
                              : n.imageUrl),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (orderProductName.isNotEmpty)
                                Text(
                                  orderProductName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF111111),
                                  ),
                                ),
                              if (orderOrderId.isNotEmpty ||
                                  orderItemsCount != null ||
                                  orderTotal != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _orderMetaLine(
                                    orderId: orderOrderId,
                                    itemsCount: orderItemsCount,
                                    total: orderTotal,
                                    currency: orderCurrency,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: const Color(0xFF777777),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else if (n.imageUrl != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _notificationImage(n.imageUrl),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(n.createdAt),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFFAAAAAA),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 36,
              color: Color(0xFFCCCCCC),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Notifications',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF111111),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _filter == 'All'
                ? "You're all caught up!"
                : 'No ${_filter.toLowerCase()} notifications yet.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF999999),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  (IconData, Color, Color) _getIconStyle(String type) {
    return switch (type) {
      'order' => (
          Icons.inventory_2_outlined,
          const Color(0xFF2563EB),
          const Color(0xFFEFF6FF)
        ),
      'price-drop' => (
          Icons.trending_down_rounded,
          const Color(0xFF16A34A),
          const Color(0xFFF0FDF4)
        ),
      'offer' => (
          Icons.local_offer_outlined,
          const Color(0xFFD97706),
          const Color(0xFFFFFBEB)
        ),
      'style' => (
          Icons.auto_awesome,
          const Color(0xFF9333EA),
          const Color(0xFFFAF5FF)
        ),
      'new-arrival' => (
          Icons.fiber_new_outlined,
          const Color(0xFFDB2777),
          const Color(0xFFFDF2F8)
        ),
      _ => (
          Icons.notifications_outlined,
          const Color(0xFF666666),
          const Color(0xFFF5F5F5)
        ),
    };
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }

  String _orderMetaLine({
    required String orderId,
    required int? itemsCount,
    required double? total,
    required String currency,
  }) {
    final parts = <String>[];
    if (orderId.isNotEmpty) {
      parts.add('Order #${orderId.substring(0, 6)}');
    }
    if (itemsCount != null) {
      parts.add('$itemsCount items');
    }
    if (total != null) {
      parts.add('$currency ${total.toStringAsFixed(2)}');
    }
    return parts.join(' • ');
  }

  Widget _notificationImage(String? imageUrl) {
    const double size = 80;
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: size,
        height: size,
        color: const Color(0xFFF0F0F0),
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFFBBBBBB),
          size: 22,
        ),
      );
    }

    // All product images are local assets
    return Image.asset(
      imageUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: 160,
      cacheHeight: 160,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        color: const Color(0xFFF0F0F0),
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFFBBBBBB),
          size: 22,
        ),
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
        color: const Color(0xFFF0F0F0),
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFFBBBBBB),
          size: 22,
        ),
      ),
    );
  }
}
