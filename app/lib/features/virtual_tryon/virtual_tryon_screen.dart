import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/models/product_model.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/app_colors.dart';
import 'virtual_tryon_result_model.dart';
import 'virtual_tryon_service.dart';
import 'widgets/image_picker_widget.dart';
import 'widgets/tryon_result_card.dart';

/// Full-screen Two-Phase Virtual Try-On experience.
class VirtualTryOnScreen extends ConsumerStatefulWidget {
  final String productId;
  const VirtualTryOnScreen({super.key, required this.productId});

  @override
  ConsumerState<VirtualTryOnScreen> createState() => _VirtualTryOnScreenState();
}

class _VirtualTryOnScreenState extends ConsumerState<VirtualTryOnScreen> {
  final _service = VirtualTryOnService();

  XFile? _pickedImage;
  VirtualTryOnResult? _result;
  int _currentStep = 0; // 0: Idle, 2: Analyzing Look
  String? _error;
  ResponseLanguage _selectedLanguage = ResponseLanguage.english;

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ImagePickerSheet(
        onImagePicked: (file) {
          setState(() {
            _pickedImage = file;
            _result = null;
            _error = null;
            _currentStep = 0;
          });
        },
      ),
    );
  }

  Future<void> _runAnalysis(ProductModel product) async {
    if (_pickedImage == null) return;

    setState(() {
      _currentStep = 2; // Starts immediately at phase 2 now
      _error = null;
      _result = null;
    });

    _service.setResponseLanguage(_selectedLanguage);

    try {
      Uint8List? productBytes;
      if (product.images.isNotEmpty) {
        final url = product.images.first;
        try {
          final byteData = await DefaultAssetBundle.of(context).load(url);
          productBytes = byteData.buffer.asUint8List();
        } catch (e) {
          debugPrint('Failed to load asset image: $e');
        }
      }

      final result = await _service.analyze(
        imageFile: _pickedImage!,
        productImageBytes: productBytes,
        product: product,
        onStepChange: (step) {
          if (mounted) setState(() => _currentStep = step);
        },
      );
      if (mounted) {
        setState(() {
          _result = result;
          _currentStep = 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _currentStep = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncProduct = ref.watch(productProvider(widget.productId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: asyncProduct.when(
        data: (product) {
          if (product == null) return const Center(child: Text('Product not found.'));
          return _buildBody(product);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildBody(ProductModel product) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1A1A1A), size: 20),
            ),
          ),
          title: Text(
            'Virtual Try-On',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          centerTitle: true,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _productMiniCard(product),
                const SizedBox(height: 24),

                if (_pickedImage == null) ...[
                  _uploadPrompt(),
                ] else if (_result == null) ...[
                  UserPhotoPreview(
                    imageFile: File(_pickedImage!.path),
                    onRemove: () => setState(() {
                      _pickedImage = null;
                      _result = null;
                      _error = null;
                      _currentStep = 0;
                    }),
                  ),
                  const SizedBox(height: 16),

                  if (_currentStep == 0) ...[
                    // Language Selector
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _languageOption(
                              label: 'English',
                              isSelected: _selectedLanguage == ResponseLanguage.english,
                              onTap: () => setState(() => _selectedLanguage = ResponseLanguage.english),
                            ),
                            _languageOption(
                              label: 'العربية',
                              isSelected: _selectedLanguage == ResponseLanguage.arabic,
                              onTap: () => setState(() => _selectedLanguage = ResponseLanguage.arabic),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _runAnalysis(product),
                        icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                        label: const Text('Generate Try-On & Analyze'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1A1A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ],

                if (_currentStep > 0) ...[
                  const SizedBox(height: 24),
                  _loadingWidget(),
                ],

                if (_error != null) ...[
                  const SizedBox(height: 24),
                  _errorWidget(product),
                ],

                if (_result != null) ...[
                  const SizedBox(height: 24),
                  _resultWidgets(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _productMiniCard(ProductModel product) {
    final image = product.images.isNotEmpty ? product.images.first : 'assets/logo.png';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFBFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(image, width: 60, height: 60, fit: BoxFit.cover, cacheWidth: 120, cacheHeight: 120, errorBuilder: (_, __, ___) => Container(width: 60, height: 60, color: AppColors.muted)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.brandId.toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.orange, letterSpacing: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.currency} ${(product.salePrice ?? product.price).toStringAsFixed(2)}',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.mutedForeground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadPrompt() {
    return GestureDetector(
      onTap: _showImagePicker,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9F7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.orange.withOpacity(0.3), width: 1.5, strokeAlign: BorderSide.strokeAlignInside),
        ),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: AppColors.orange.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.add_a_photo_rounded, size: 32, color: AppColors.orange),
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Your Photo',
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Get a brutally honest AI review of how\\nthis outfit looks on you',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.mutedForeground, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingWidget() {
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 34, color: AppColors.orange),
            )
            .animate(onPlay: (c) => c.repeat())
            .scaleXY(begin: 0.9, end: 1.05, duration: 900.ms, curve: Curves.easeInOut)
            .then()
            .scaleXY(begin: 1.05, end: 0.9, duration: 900.ms, curve: Curves.easeInOut),
            const SizedBox(height: 20),
            Text(
              'AI is analyzing your style...',
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .fadeIn(duration: 800.ms),
            const SizedBox(height: 8),
            Text(
              'Checking fit, color match & styling tips',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white54),
            ),
            const SizedBox(height: 24),
            Shimmer.fromColors(
              baseColor: Colors.white12,
              highlightColor: Colors.white30,
              child: Column(
                children: [
                  Container(height: 10, width: double.infinity, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5))),
                  const SizedBox(height: 10),
                  Container(height: 10, width: 220, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5))),
                  const SizedBox(height: 10),
                  Container(height: 10, width: 160, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5))),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _loadingStepItem({required bool isActive, required bool isDone, required String text}) {
    return Row(
      children: [
        if (isDone)
          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20)
        else if (isActive)
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange))
        else
          const Icon(Icons.radio_button_unchecked, color: AppColors.muted, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? const Color(0xFF1A1A1A) : AppColors.mutedForeground,
            ),
          ),
        ),
      ],
    );
  }

  Widget _errorWidget(ProductModel product) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.destructive.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.destructive.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, size: 40, color: AppColors.destructive),
          const SizedBox(height: 12),
          const Text('Analysis Failed', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          Text(_error ?? 'Unknown error', textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _runAnalysis(product),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verdictBadge(Verdict verdict) {
    Color badgeColor;
    if (verdict.label.toLowerCase().contains('perfect')) {
      badgeColor = AppColors.success;
    } else if (verdict.label.toLowerCase().contains('good')) {
      badgeColor = const Color(0xFF3B82F6);
    } else if (verdict.label.toLowerCase().contains('think')) {
      badgeColor = AppColors.orange;
    } else {
      badgeColor = AppColors.destructive;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(verdict.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                verdict.label,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: badgeColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            verdict.honestSummary,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF333333), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _resultWidgets() {
    final r = _result!;
    return Column(
      children: [
        if (r.generatedImageBytes != null) ...[
          Container(
            width: double.infinity,
            height: 400,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))],
              image: DecorationImage(
                image: MemoryImage(r.generatedImageBytes!),
                fit: BoxFit.cover,
              ),
            ),
          ).animate().fadeIn(duration: 500.ms).scaleXY(begin: 0.95, end: 1.0),
          const SizedBox(height: 24),
        ],

        _verdictBadge(r.verdict)
          .animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0),
        const SizedBox(height: 24),
        ScoresCard(data: r.scores)
          .animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.15, end: 0),
        FitAssessmentCard(data: r.fitAssessment)
          .animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.15, end: 0),
        TryOnSummaryCard(data: r.tryOnSummary)
          .animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.15, end: 0),
        StylingTipsCard(tips: r.stylingTips)
          .animate().fadeIn(duration: 400.ms, delay: 400.ms).slideY(begin: 0.15, end: 0),
        WarningsCard(items: r.warnings)
          .animate().fadeIn(duration: 400.ms, delay: 500.ms).slideY(begin: 0.15, end: 0),

        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _pickedImage = null;
                _result = null;
                _error = null;
                _currentStep = 0;
              });
              _showImagePicker();
            },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Try Another Photo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1A1A1A),
              side: const BorderSide(color: Color(0xFF1A1A1A), width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 600.ms),
      ],
    );
  }

  Widget _languageOption({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? const Color(0xFF1A1A1A) : AppColors.mutedForeground,
          ),
        ),
      ),
    );
  }
}
