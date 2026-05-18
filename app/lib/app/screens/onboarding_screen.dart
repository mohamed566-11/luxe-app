import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);

  final List<_OnboardingSlide> slides = const [
    _OnboardingSlide(
      title: 'Discover Fashion',
      description: 'Explore curated collections from top brands',
      imageAsset: 'assets/images/onboarding_1.png',
    ),
    _OnboardingSlide(
      title: 'Try Before You Buy',
      description: 'AI Virtual Try-On technology',
      imageAsset: 'assets/images/onboarding_3.png',
      highlight: 'AI Virtual Try-On',
    ),
    _OnboardingSlide(
      title: 'Your Size, Perfectly',
      description: 'Smart sizing with AI measurement',
      imageAsset: 'assets/images/onboarding_2.png',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  void _next() async {
    if (_currentIndex.value < slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_seen', true);
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: PageView.builder(
          controller: _controller,
          onPageChanged: (index) => _currentIndex.value = index,
          itemCount: slides.length,
          itemBuilder: (context, index) {
            final slide = slides[index];
            return Column(
              children: [
                Expanded(
                  flex: 6,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          slide.imageAsset,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.white70,
                                Colors.white,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          slide.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.description,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        if (slide.highlight != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC74328),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              slide.highlight!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        ValueListenableBuilder<int>(
                          valueListenable: _currentIndex,
                          builder: (context, currentIdx, _) => Row(
                            children: List.generate(
                              slides.length,
                              (dotIndex) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.only(right: 6),
                                height: 8,
                                width: currentIdx == dotIndex ? 32 : 8,
                                decoration: BoxDecoration(
                                  color: currentIdx == dotIndex
                                      ? const Color(0xFF1A1A1A)
                                      : const Color(0xFFD1D5DB),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: ValueListenableBuilder<int>(
                            valueListenable: _currentIndex,
                            builder: (context, currentIdx, _) => ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A1A1A),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _next,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    currentIdx == slides.length - 1
                                        ? 'Get Started'
                                        : 'Continue',
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('onboarding_seen', true);
                            if (mounted) context.go('/login');
                          },
                          child: const Text(
                            'I have an account',
                            style: TextStyle(color: Color(0xFF6B7280)),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final String title;
  final String description;
  final String imageAsset;
  final String? highlight;

  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.imageAsset,
    this.highlight,
  });
}
