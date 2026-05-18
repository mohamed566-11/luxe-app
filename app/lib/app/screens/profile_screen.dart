import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/auth_providers.dart';
import '../../core/providers/data_providers.dart';
import '../../core/models/order_model.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../core/models/user_profile.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authStateProvider).value;
    final profileAsync = ref.watch(userProfileProvider);

    // Redirect if not logged in
    if (authUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login');
      });
      return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: const Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: profileAsync.when(
        data: (profile) {
          final fallbackName = (authUser.displayName ?? '').trim();
          final fallbackEmail = authUser.email ?? '';
          final fallbackHandle = authUser.uid.isNotEmpty
              ? 'User ${authUser.uid.substring(0, 6)}'
              : 'User';
          final userProfile = profile ??
              UserProfile(
                uid: authUser.uid,
                name: fallbackName.isNotEmpty
                    ? fallbackName
                    : (fallbackEmail.isNotEmpty
                        ? fallbackEmail.split('@').first
                        : fallbackHandle),
                email: fallbackEmail,
                role: 'customer',
              );

          return CustomScrollView(
            slivers: [
              _buildHeader(userProfile),
              SliverToBoxAdapter(
                child: _buildOverview(userProfile),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildHeader(UserProfile userProfile) {
    final coverProvider = _imageProviderFromPath(userProfile.coverUrl);
    final avatarProvider = _imageProviderFromPath(userProfile.photoUrl);
    final displayEmail =
        userProfile.email.isNotEmpty ? userProfile.email : 'No email on file';

    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          color: Colors.white,
          style: IconButton.styleFrom(backgroundColor: Colors.black26),
          onPressed: () async {
            await ref.read(authServiceProvider).signOut();
            if (mounted) context.go('/login');
          },
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: () => _showImageSourceActionSheet(userProfile),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.muted,
                  image: coverProvider != null
                      ? DecorationImage(image: coverProvider, fit: BoxFit.cover)
                      : null,
                ),
                child: coverProvider == null
                    ? const Center(
                        child: Icon(Icons.add_photo_alternate_outlined,
                            size: 40, color: AppColors.mutedForeground))
                    : null,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.05),
                    Colors.black.withOpacity(0.55),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () => _showImageSourceActionSheet(userProfile),
                    child: Stack(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            color: AppColors.muted,
                          ),
                          child: ClipOval(
                            child: avatarProvider != null
                                ? Image(
                                    image: avatarProvider,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.person,
                                      size: 46,
                                      color: AppColors.mutedForeground,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 46,
                                    color: AppColors.mutedForeground,
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: AppColors.orange,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black26, blurRadius: 4)
                              ],
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          userProfile.name,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          displayEmail,
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: () => _showEditProfileDialog(userProfile),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _imageProviderFromPath(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('assets/')) return AssetImage(path);
    return FileImage(File(path));
  }

  Widget _buildOverview(UserProfile profile) {
    final wishlistCount = ref.watch(wishlistProvider).length;
    final ordersAsync = ref.watch(userOrdersProvider);
    final colors = Theme.of(context).colorScheme;

    return ordersAsync.when(
      data: (orders) {
        final totalOrders = orders.length;
        final totalSpent = orders.fold<double>(0, (sum, o) => sum + o.total);
        final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

        final stats = [
          _StatItem(
              label: 'Total Orders',
              value: '$totalOrders',
              icon: Icons.shopping_bag_outlined,
              color: Colors.blue),
          _StatItem(
              label: 'Wishlist',
              value: '$wishlistCount',
              icon: Icons.favorite_border,
              color: Colors.red),
          _StatItem(
              label: 'Spent',
              value: formatter.format(totalSpent),
              icon: Icons.trending_up,
              color: Colors.green),
        ];

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Dashboard Overview',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black)),
              const SizedBox(height: 16),

              // Stats Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stats.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, i) {
                  final s = stats[i];
                  final c = s.color;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: c.shade50,
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(s.icon, size: 20, color: c.shade600),
                        ),
                        const Spacer(),
                        Text(s.value,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.black)),
                        Text(s.label,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.black.withOpacity(0.5))),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Recent Orders
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Orders',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface)),
                  TextButton(
                      onPressed: () {},
                      child: Text('View All',
                          style: TextStyle(color: colors.primary))),
                ],
              ),
              const SizedBox(height: 12),
              if (orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                      child: Text('No orders yet',
                          style: TextStyle(
                              color: colors.onSurface.withOpacity(0.6)))),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders.length > 5 ? 5 : orders.length,
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    return _buildOrderCard(o, colors);
                  },
                ),

              const SizedBox(height: 24),
              // Account Settings
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Account Settings',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black)),
                    const SizedBox(height: 16),
                    _buildSettingItem(Icons.location_on_outlined, 'Addresses',
                        'Manage shipping addresses', colors, profile),
                    const SizedBox(height: 12),
                    _buildSettingItem(Icons.payment_outlined, 'Payment Methods',
                        'Manage your saved cards', colors, profile),
                    const SizedBox(height: 12),
                    _buildSettingItem(Icons.security_outlined, 'Security',
                        'Password, biometric, and sessions', colors, profile),
                    const SizedBox(height: 12),
                    _buildSettingItem(Icons.help_outline, 'Help & Support',
                        'FAQ, Contact us', colors, profile),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(40.0),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Text('Error loading profile data: $e'),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel o, ColorScheme colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order #${o.id.substring(0, 8)}',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: colors.onSurface)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: o.status == 'Delivered'
                      ? Colors.green.shade50
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(o.status,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: o.status == 'Delivered'
                            ? Colors.green.shade700
                            : Colors.blue.shade700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${o.items.length} items',
                  style: TextStyle(
                      fontSize: 13, color: colors.onSurface.withOpacity(0.6))),
              Text(DateFormat('MMM d, yyyy').format(o.createdAt),
                  style: TextStyle(
                      fontSize: 13, color: colors.onSurface.withOpacity(0.6))),
              Text('EGP ${o.total.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: colors.onSurface)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle,
      ColorScheme colors, UserProfile profile) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration:
            BoxDecoration(color: colors.secondary, shape: BoxShape.circle),
        child: Icon(icon, color: colors.onSurface),
      ),
      title: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 15)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 13, color: Colors.black.withOpacity(0.5))),
      trailing: Icon(Icons.chevron_right, color: Colors.black.withOpacity(0.3)),
      onTap: () {
        if (title == 'Addresses') _showAddressManager(profile);
        if (title == 'Payment Methods') _showPaymentManager(profile);
        if (title == 'Security') _showSecurityDialog(profile);
        if (title == 'Help & Support') _showHelpSupportDialog(profile);
      },
    );
  }

  void _showAddressManager(UserProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Manage Addresses',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black)),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.black)),
          ]),
          const SizedBox(height: 20),
          Expanded(
            child: profile.addresses.isEmpty
                ? const Center(
                    child: Text('No addresses added yet.',
                        style: TextStyle(color: Colors.black54)))
                : ListView.builder(
                    itemCount: profile.addresses.length,
                    itemBuilder: (context, i) {
                      final addr = profile.addresses[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: const Color(0xFFF8F8F8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(addr['label'] ?? 'Home',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black)),
                          subtitle: Text(addr['address'] ?? '',
                              style: const TextStyle(color: Colors.black54)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () {
                              final newAddrs = List<Map<String, dynamic>>.from(
                                  profile.addresses)
                                ..removeAt(i);
                              _updateProfile(profile, addresses: newAddrs);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showAddAddressDialog(profile),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Add New Address'),
          ),
        ]),
      ),
    );
  }

  void _showAddAddressDialog(UserProfile profile) {
    final labelCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Address',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: labelCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Label (e.g. Home)',
              labelStyle: TextStyle(color: Colors.black54),
            ),
          ),
          TextField(
            controller: addrCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Full Address',
              labelStyle: TextStyle(color: Colors.black54),
            ),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (labelCtrl.text.isNotEmpty && addrCtrl.text.isNotEmpty) {
                final newAddrs = List<Map<String, dynamic>>.from(
                    profile.addresses)
                  ..add({'label': labelCtrl.text, 'address': addrCtrl.text});
                _updateProfile(profile, addresses: newAddrs);
                Navigator.of(context).pop(); // Pop Dialog
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showPaymentManager(UserProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Payment Methods',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black)),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.black)),
          ]),
          const SizedBox(height: 20),
          Expanded(
            child: profile.paymentMethods.isEmpty
                ? const Center(
                    child: Text('No payment methods added yet.',
                        style: TextStyle(color: Colors.black54)))
                : ListView.builder(
                    itemCount: profile.paymentMethods.length,
                    itemBuilder: (context, i) {
                      final pay = profile.paymentMethods[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: const Color(0xFFF8F8F8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: const Icon(Icons.credit_card,
                              color: AppColors.orange),
                          title: Text(pay['name'] ?? 'Card',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black)),
                          subtitle: Text(
                              pay['number'] != null
                                  ? '**** **** **** ${pay['number'].toString().length >= 4 ? pay['number'].toString().substring(pay['number'].toString().length - 4) : pay['number']}'
                                  : 'Cash on Delivery',
                              style: const TextStyle(color: Colors.black54)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () {
                              final newPays = List<Map<String, dynamic>>.from(
                                  profile.paymentMethods)
                                ..removeAt(i);
                              _updateProfile(profile, paymentMethods: newPays);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showAddPaymentDialog(profile),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Add New Card'),
          ),
        ]),
      ),
    );
  }

  void _showAddPaymentDialog(UserProfile profile) {
    final nameCtrl = TextEditingController();
    final numCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Payment Method',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: nameCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Card Name',
              labelStyle: TextStyle(color: Colors.black54),
            ),
          ),
          TextField(
            controller: numCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Card Number',
              labelStyle: TextStyle(color: Colors.black54),
            ),
            keyboardType: TextInputType.number,
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && numCtrl.text.isNotEmpty) {
                final newPays =
                    List<Map<String, dynamic>>.from(profile.paymentMethods)
                      ..add({
                        'name': nameCtrl.text,
                        'number': numCtrl.text,
                        'type': 'visa'
                      });
                _updateProfile(profile, paymentMethods: newPays);
                Navigator.of(context).pop(); // Pop Dialog
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(UserProfile profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    final phoneCtrl = TextEditingController(text: profile.phone);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: nameCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Name',
              labelStyle: TextStyle(color: Colors.black54),
            ),
          ),
          TextField(
            controller: phoneCtrl,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              labelText: 'Phone',
              labelStyle: TextStyle(color: Colors.black54),
            ),
            keyboardType: TextInputType.phone,
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              _updateProfile(profile,
                  name: nameCtrl.text, phone: phoneCtrl.text);
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showImageSourceActionSheet(UserProfile profile) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Update Photo',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black)),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppColors.orange),
            title: const Text('Profile Photo',
                style: TextStyle(fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(context);
              _pickImage(profile, isCover: false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.image_outlined, color: AppColors.orange),
            title: const Text('Cover Photo',
                style: TextStyle(fontWeight: FontWeight.w600)),
            onTap: () {
              Navigator.pop(context);
              _pickImage(profile, isCover: true);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<void> _pickImage(UserProfile profile, {bool isCover = false}) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final prefix = isCover ? 'cover' : 'profile';
      // Add timestamp to prevent image caching issues
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName =
          '${prefix}_${profile.uid}_$timestamp${p.extension(image.path)}';
      final localPath = p.join(appDir.path, fileName);

      final savedImage = await File(image.path).copy(localPath);

      if (isCover) {
        _updateProfile(profile, coverUrl: savedImage.path);
      } else {
        _updateProfile(profile, photoUrl: savedImage.path);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '${isCover ? 'Cover' : 'Profile'} photo updated locally.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save image locally: $e')),
        );
      }
    }
  }

  void _showSecurityDialog(UserProfile profile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Settings',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Manage your security preferences.',
                style: TextStyle(color: Colors.black54)),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.password),
              title: Text('Change Password'),
              trailing: Icon(Icons.chevron_right),
            ),
            ListTile(
              leading: Icon(Icons.fingerprint),
              title: Text('Biometric Authentication'),
              trailing: Icon(Icons.chevron_right),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  void _showHelpSupportDialog(UserProfile profile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Need help? Contact our team.',
                style: TextStyle(color: Colors.black54)),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.email_outlined),
              title: Text('Email Support'),
              subtitle: Text('support@luxe.com'),
            ),
            ListTile(
              leading: Icon(Icons.phone_outlined),
              title: Text('Call Us'),
              subtitle: Text('+1 234 567 890'),
            ),
            ListTile(
              leading: Icon(Icons.question_answer_outlined),
              title: Text('FAQ'),
              trailing: Icon(Icons.open_in_new),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _updateProfile(UserProfile profile,
      {String? name,
      String? phone,
      String? photoUrl,
      String? coverUrl,
      List<Map<String, dynamic>>? addresses,
      List<Map<String, dynamic>>? paymentMethods}) async {
    final updated = UserProfile(
      uid: profile.uid,
      name: name ?? profile.name,
      email: profile.email,
      role: profile.role,
      phone: phone ?? profile.phone,
      photoUrl: photoUrl ?? profile.photoUrl,
      coverUrl: coverUrl ?? profile.coverUrl,
      addresses: addresses ?? profile.addresses,
      paymentMethods: paymentMethods ?? profile.paymentMethods,
    );
    await ref.read(firestoreServiceProvider).updateUser(updated);
    if (mounted) {
      ref.invalidate(userProfileProvider);
    }
  }
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  final MaterialColor color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}
