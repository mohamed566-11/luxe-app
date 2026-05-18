import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/providers/data_providers.dart';
import '../../core/models/product_model.dart';
import '../widgets/product_card.dart';

const _defaultTrending = [
  'Oversized Blazer',
  'White Sneakers',
  'Linen Set',
  'Summer Dresses',
  'Leather Bags',
  'Denim Jeans',
];



class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _showResults = false;
  bool _isLoading = false;
  List<String> _suggestions = [];
  List<ProductModel> _results = [];
  List<String> _recent = [];
  List<String> _trending = List<String>.from(_defaultTrending);
  String _activeFilter = 'All';
  String _activeSort = 'Relevance';
  Timer? _debounce;

  double _effectivePrice(ProductModel p) => p.salePrice ?? p.price;

  List<ProductModel> _visibleResults = [];

  void _updateVisibleResults() {
    var list = [..._results];
    if (_activeFilter == 'On Sale') {
      list = list.where((p) => (p.salePrice ?? 0) > 0).toList();
    } else if (_activeFilter == 'In Stock') {
      list = list.where((p) => p.stock > 0).toList();
    }
    switch (_activeSort) {
      case 'Price: Low':
        list.sort((a, b) => _effectivePrice(a).compareTo(_effectivePrice(b)));
        break;
      case 'Price: High':
        list.sort((a, b) => _effectivePrice(b).compareTo(_effectivePrice(a)));
        break;
      case 'Rating':
        list.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
        break;
    }
    _visibleResults = list;
  }

  void _onSearch(String q) {
    final query = q.trim();
    setState(() {
      _showResults = query.isNotEmpty;
      _suggestions = query.isEmpty
          ? []
          : _trending
              .where((s) => s.toLowerCase().contains(query.toLowerCase()))
              .take(4)
              .toList();
    });

    _debounce?.cancel();
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _updateVisibleResults();
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    _debounce = Timer(const Duration(milliseconds: 350), () {
      final allProducts = ref.read(productsProvider).valueOrNull ?? [];
      
      // Advanced multi-word search
      final queryWords = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      
      final matched = allProducts.where((p) {
        // Create a single searchable string for each product
        final searchableText = [
          p.name,
          p.categoryId,
          p.description,
        ].join(' ').toLowerCase();

        // Check if EVERY word in the user's query exists in the searchable text
        return queryWords.every((word) => searchableText.contains(word));
      }).toList();

      if (mounted) {
        setState(() {
          _results = matched;
          _updateVisibleResults();
          _isLoading = false;
        });
      }
    });
  }

  void _setQuery(String q) {
    _ctrl.text = q;
    _onSearch(q);
    _addRecentSearch(q);
    setState(() => _suggestions = []);
  }

  void _clearSearch() {
    _ctrl.clear();
    _onSearch('');
    _focusNode.requestFocus();
  }

  @override
  void initState() {
    super.initState();
    _loadSearchPrefs();
  }

  Future<void> _loadSearchPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRecent = prefs.getStringList('recent_searches') ?? [];
    final savedTrending = prefs.getStringList('trending_searches');
    if (mounted) {
      setState(() {
        _recent = savedRecent;
        _trending = savedTrending ?? List<String>.from(_defaultTrending);
      });
    }
  }

  Future<void> _addRecentSearch(String q) async {
    final query = q.trim();
    if (query.isEmpty) return;
    final updated =
        [query, ..._recent.where((s) => s != query)].take(8).toList();
    setState(() => _recent = updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recent_searches', updated);
  }

  Future<void> _clearRecent() async {
    setState(() => _recent = []);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent_searches');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            // Suggestions dropdown
            if (_suggestions.isNotEmpty) _buildSuggestionsDropdown(),
            Expanded(
              child: _showResults ? _buildResultsView() : _buildDiscoveryView(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search',
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: TextField(
              controller: _ctrl,
              focusNode: _focusNode,
              autofocus: false,
              onChanged: _onSearch,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.black,
              ),
              decoration: InputDecoration(
                hintText: 'What are you looking for?',
                hintStyle: GoogleFonts.inter(
                  color: const Color(0xFFB0B0B0),
                  fontSize: 14,
                ),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.search_rounded,
                      color: Color(0xFF1A1A1A), size: 24),
                ),
                suffixIcon: _ctrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: Color(0xFF1A1A1A), size: 20),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Suggestions Dropdown ───────────────────────────────────────────────────
  Widget _buildSuggestionsDropdown() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          children: _suggestions
              .map((s) => InkWell(
                    onTap: () => _setQuery(s),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              size: 16, color: Color(0xFF999999)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(s,
                                style: GoogleFonts.inter(
                                    fontSize: 14, color: const Color(0xFF1A1A1A))),
                          ),
                          const Icon(Icons.north_west_rounded,
                              size: 14, color: Color(0xFF999999)),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  // ── Discovery (empty state) ────────────────────────────────────────────────
  Widget _buildDiscoveryView() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        // Recent searches
        if (_recent.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              TextButton(
                onPressed: _clearRecent,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.mutedForeground,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Clear All', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _recent
                .map((s) => _chip(
                      s,
                      trailing: Icons.close_rounded,
                      onTap: () => _setQuery(s),
                      onTrailingTap: () {
                        setState(() => _recent.remove(s));
                      },
                    ))
                .toList(),
          ),
          const SizedBox(height: 36),
        ],

      ],
    );
  }

  // ── Results ────────────────────────────────────────────────────────────────
  Widget _buildResultsView() {
    final visible = _visibleResults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Results header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isLoading
                    ? 'Searching...'
                    : '${visible.length} results for "${_ctrl.text}"',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              // Sort chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _sortChip('Relevance'),
                    const SizedBox(width: 8),
                    _sortChip('Price: Low'),
                    const SizedBox(width: 8),
                    _sortChip('Price: High'),
                    const SizedBox(width: 8),
                    _sortChip('Rating'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Content
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : visible.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: visible.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.55,
                      ),
                      itemBuilder: (context, i) {
                        final p = visible[i];
                        return ProductCard(
                          id: p.id,
                          imageUrl:
                              p.images.isNotEmpty ? p.images.first : '',
                          name: p.name,
                          price: p.salePrice ?? p.price,
                          originalPrice:
                              p.salePrice != null ? p.price : null,
                          currency: p.currency,
                          rating: p.ratingAvg,
                          colors: p.colorObjects,
                          onTap: () => context.go('/product/${p.id}'),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different keyword',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF1A1A1A)),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }

  Widget _chip(
    String label, {
    IconData? trailing,
    bool outlined = false,
    VoidCallback? onTap,
    VoidCallback? onTrailingTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: outlined ? Colors.white : const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: outlined ? const Color(0xFFEAEAEA) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onTrailingTap ?? onTap,
                child: Icon(trailing, size: 16, color: const Color(0xFF1A1A1A)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    final isActive = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
          _updateVisibleResults();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A1A1A) : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isActive ? Colors.white : const Color(0xFF555555),
          ),
        ),
      ),
    );
  }

  Widget _sortChip(String label) {
    final isActive = _activeSort == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeSort = label;
          _updateVisibleResults();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isActive ? Colors.white : const Color(0xFF555555),
          ),
        ),
      ),
    );
  }
}
