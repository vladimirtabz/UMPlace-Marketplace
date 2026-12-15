import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../users/screens/main_layout.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isCompleting = false;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      title: 'Welcome to UMPlace',
      description:
          'The exclusive marketplace for University of Mindanao students. Buy and sell textbooks, electronics, uniforms, and more with people you trust.',
      imagePath: 'assets/images/LOGO.png',
    ),
    _OnboardingData(
      title: 'Escrow-Protected Trades',
      description:
          'Pay safely with GCash or Maya. Your money stays securely in escrow until you meet on campus, inspect the item, and confirm receipt.',
      icon: Icons.verified_user_outlined,
    ),
    _OnboardingData(
      title: 'Trust Score & Listing Limits',
      description:
          'Everyone starts with a Trust Score of 80. Higher scores unlock more simultaneous listings and build buyer confidence.',
      icon: Icons.list_alt_rounded,
      showTierGuide: true,
    ),
    _OnboardingData(
      title: 'Boost Your Score (+20)',
      description:
          'Verify your UM Student ID in your Profile anytime to gain a Verified badge and an instant +20 Trust Score boost.',
      icon: Icons.badge_outlined,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await AuthService().completeOnboarding();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainLayout()),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Skip button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Step ${_currentPage + 1} of ${_pages.length}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton(
                    onPressed: _isCompleting ? null : _finishOnboarding,
                    child: Text(
                      isLastPage ? '' : 'Skip',
                      style: const TextStyle(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          width: 136,
                          height: 136,
                          decoration: BoxDecoration(
                            color: AppColors.maroonTint,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.maroon.withValues(alpha: 0.14),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: page.imagePath != null
                                ? Image.asset(
                                    page.imagePath!,
                                    width: 78,
                                    height: 78,
                                    errorBuilder: (c, e, s) => const Icon(
                                      Icons.school_outlined,
                                      size: 64,
                                      color: AppColors.maroon,
                                    ),
                                  )
                                : Icon(
                                    page.icon!,
                                    size: 64,
                                    color: AppColors.maroon,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          page.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          page.description,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (page.showTierGuide) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Column(
                              children: [
                                _TierRow(
                                  score: '90+ pts',
                                  limit: 'Up to 3 active listings',
                                  color: AppColors.success,
                                ),
                                Divider(height: 16),
                                _TierRow(
                                  score: '80–89 pts',
                                  limit: 'Up to 2 active listings',
                                  color: AppColors.maroon,
                                ),
                                Divider(height: 16),
                                _TierRow(
                                  score: '60–79 pts',
                                  limit: '1 active listing',
                                  color: AppColors.warning,
                                ),
                                Divider(height: 16),
                                _TierRow(
                                  score: 'Below 60',
                                  limit: 'Posting restricted',
                                  color: AppColors.error,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Indicators & Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AppColors.maroon
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_currentPage > 0) ...[
                    TextButton(
                      onPressed: _isCompleting
                          ? null
                          : () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeInOut,
                              );
                            },
                      child: const Text(
                        'Back',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  ElevatedButton(
                    onPressed: _isCompleting
                        ? null
                        : () {
                            if (isLastPage) {
                              _finishOnboarding();
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: _isCompleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isLastPage ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  final String score;
  final String limit;
  final Color color;

  const _TierRow({
    required this.score,
    required this.limit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            score,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: color,
            ),
          ),
        ),
        Text(
          limit,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _OnboardingData {
  final String title;
  final String description;
  final IconData? icon;
  final String? imagePath;
  final bool showTierGuide;

  const _OnboardingData({
    required this.title,
    required this.description,
    this.icon,
    this.imagePath,
    this.showTierGuide = false,
  });
}
