import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/data_providers.dart';

class VirtualWardrobeScreen extends ConsumerStatefulWidget {
  const VirtualWardrobeScreen({super.key});
  @override
  ConsumerState<VirtualWardrobeScreen> createState() =>
      _VirtualWardrobeScreenState();
}

class _VirtualWardrobeScreenState extends ConsumerState<VirtualWardrobeScreen> {
  String _category = 'All';
  String _view = 'grid'; // grid, planner

  final _categories = [
    'All',
    'Tops',
    'Bottoms',
    'Dresses',
    'Shoes',
    'Accessories'
  ];
  final _items = [
    {
      'name': 'White Shirt',
      'brand': 'Zara',
      'image': 'assets/images/men_shirt_1.png',
      'worn': 5,
      'category': 'Tops'
    },
    {
      'name': 'Black Dress',
      'brand': 'H&M',
      'image': 'assets/images/women_dress_1.png',
      'worn': 3,
      'category': 'Dresses'
    },
    {
      'name': 'Blue Jeans',
      'brand': "Levi's",
      'image': 'assets/images/men_cargo_1.png',
      'worn': 8,
      'category': 'Bottoms'
    },
    {
      'name': 'Sneakers',
      'brand': 'Nike',
      'image': 'assets/images/onboarding_1.png',
      'worn': 12,
      'category': 'Shoes'
    }
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _category == 'All'
        ? _items
        : _items.where((i) => i['category'] == _category).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: AppColors.border, height: 1)),
        title: Text('My Wardrobe (${_items.length} pieces)',
            style: const TextStyle(color: AppColors.foreground, fontSize: 18)),
        actions: [
          IconButton(
              onPressed: () => setState(() => _view = 'grid'),
              icon: Icon(Icons.grid_view,
                  color: _view == 'grid'
                      ? AppColors.foreground
                      : AppColors.mutedForeground)),
          IconButton(
              onPressed: () => setState(() => _view = 'planner'),
              icon: Icon(Icons.calendar_month,
                  color: _view == 'planner'
                      ? AppColors.foreground
                      : AppColors.mutedForeground)),
          IconButton(
              onPressed: () {},
              icon: const Icon(Icons.tune, color: AppColors.mutedForeground)),
        ],
      ),
      body: Column(
        children: [
          // Categories
          Container(
            height: 54,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final active = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: active ? AppColors.foreground : AppColors.muted,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(cat,
                        style: TextStyle(
                            fontSize: 13,
                            color: active
                                ? AppColors.background
                                : AppColors.foreground)),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _view == 'grid' ? _buildGrid(filtered) : _buildPlanner(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Map<String, Object>> filtered) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length + 1,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.55),
          itemBuilder: (context, i) {
            if (i == filtered.length) {
              return Container(
                decoration: BoxDecoration(
                    border: Border.all(
                        color: AppColors.border, style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(8)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add, size: 32, color: AppColors.mutedForeground),
                    SizedBox(height: 8),
                    Text('Add Item',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground))
                  ],
                ),
              );
            }
            final item = filtered[i];
            return Container(
              decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8)),
                          child: Image.asset(
                            item['image'] as String,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            cacheWidth: 300,
                            cacheHeight: 400,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: AppColors.muted,
                              child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: AppColors.mutedForeground),
                            ),
                          ),
                        ),
                        Positioned(
                            top: 4,
                            left: 4,
                            child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(4)),
                                child: Text('Worn ${item['worn']}x',
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.black)))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['brand'] as String,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.mutedForeground)),
                        Text(item['name'] as String,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFE9EBEF), Color(0xFFF2F3F7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Wardrobe Insights',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('EGP 45',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w500)),
                                Text('Avg. Cost Per Wear',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.mutedForeground))
                              ]))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('12',
                                    style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w500)),
                                Text('Most Worn Items',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.mutedForeground))
                              ]))),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.muted,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡 Not Worn in 90 Days',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    const Text("3 items haven't been worn recently",
                        style: TextStyle(
                            fontSize: 12, color: AppColors.mutedForeground)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                minimumSize: Size.zero),
                            child: const Text('Sell',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.black))),
                        const SizedBox(width: 8),
                        OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: BorderSide(color: AppColors.border),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                minimumSize: Size.zero),
                            child: const Text('Donate',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.black))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanner() {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("This Week's Outfits",
                style: TextStyle(fontWeight: FontWeight.w600)),
            TextButton(
                onPressed: () {},
                child: const Text('Plan Week',
                    style: TextStyle(color: AppColors.primary))),
          ],
        ),
        const SizedBox(height: 12),
        ...days.map((d) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                            const Text('☀️ 24°C • Sunny',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedForeground))
                          ]),
                      TextButton(
                          onPressed: () {},
                          child: const Text('Edit',
                              style: TextStyle(color: AppColors.primary))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ..._items.take(3).map((item) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                item['image'] as String,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                cacheWidth: 120,
                                cacheHeight: 120,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 60,
                                  height: 60,
                                  color: AppColors.muted,
                                  child: const Icon(
                                      Icons.image_not_supported_outlined,
                                      color: AppColors.mutedForeground,
                                      size: 20),
                                ),
                              ),
                            ),
                          )),
                      Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: AppColors.border,
                                  style: BorderStyle.solid),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.add,
                              color: AppColors.mutedForeground)),
                    ],
                  ),
                ],
              ),
            )),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFE9EBEF), Color(0xFFF2F3F7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mix & Match Lab',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    Container(
                        height: 120,
                        decoration: BoxDecoration(
                            color: AppColors.muted,
                            borderRadius: BorderRadius.circular(8)),
                        child: const Center(
                            child: Text('Drag items here',
                                style: TextStyle(
                                    color: AppColors.mutedForeground)))),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Color Harmony:',
                            style: TextStyle(fontSize: 13)),
                        Row(children: [
                          Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: const BoxDecoration(
                                  color: Colors.green, shape: BoxShape.circle)),
                          Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: const BoxDecoration(
                                  color: Colors.green, shape: BoxShape.circle)),
                          Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: const BoxDecoration(
                                  color: Colors.green, shape: BoxShape.circle)),
                          Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: const BoxDecoration(
                                  color: Colors.grey, shape: BoxShape.circle)),
                          Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: Colors.grey, shape: BoxShape.circle)),
                        ]),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: () async {
                        final aiService = ref.read(aiServiceProvider);
                        final suggestions = await aiService.getStyleAdvice(
                            'Minimalist', 'Mix and Match');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(suggestions)));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text('Get AI Suggestions'))),
            ],
          ),
        ),
      ],
    );
  }
}
