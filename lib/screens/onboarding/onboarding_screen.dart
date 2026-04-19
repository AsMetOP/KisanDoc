// ══════════════════════════════════════════════════════════════
// onboarding_screen.dart — First-Launch Tutorial
// ══════════════════════════════════════════════════════════════
//
// WHY ONBOARDING?
//   First-time users don't know how the app works.
//   For low-literacy users, seeing the 3-step flow visually
//   is FAR more effective than reading an instructions page.
//
// UX PRINCIPLES APPLIED:
//   1. Icon-first: Large emoji/icon conveys meaning without reading
//   2. One idea per screen: Cognitive load reduction
//   3. Progressive disclosure: Don't show everything at once
//   4. Skip option: Respect users who already understand
//
// WHY PageController?
//   PageView is Flutter's horizontal swipe container.
//   PageController lets us programmatically jump between pages.
//   This powers: "Next" button + swipe gesture simultaneously.
//
// WHY AnimatedContainer for indicators?
//   The dots at the bottom show which page is active.
//   Animation makes the transition feel polished and intentional.
//   Psychology: animation draws the eye, confirming the user's action worked.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../app.dart';
import '../../screens/home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = const [
    _OnboardingPage(
      icon: '📸',
      titleKey: 'onboard_1_title',
      descKey: 'onboard_1_desc',
      color: Color(0xFF1B5E20),
    ),
    _OnboardingPage(
      icon: '🔬',
      titleKey: 'onboard_2_title',
      descKey: 'onboard_2_desc',
      color: Color(0xFF2E7D32),
    ),
    _OnboardingPage(
      icon: '💊',
      titleKey: 'onboard_3_title',
      descKey: 'onboard_3_desc',
      color: Color(0xFF388E3C),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_launched', true);
    if (mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()),);
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;

    return Scaffold(
      backgroundColor: _pages[_currentPage].color,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _completeOnboarding,
                child: Text(
                  AppStrings.get('skip', lang),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            // ── PageView
            // WHY Expanded? PageView should fill available space.
            // Without Expanded, PageView has no height constraint.
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPageWidget(
                    page: _pages[index],
                    lang: lang,
                  );
                },
              ),
            ),

            // ── Page indicators + Navigation
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLG),
              child: Column(
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        // Active dot is wider — visual emphasis
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Colors.white
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLG),

                  // Next / Get Started button
                  SizedBox(
                    width: double.infinity,
                    height: AppTheme.minTouchTarget,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _pages[_currentPage].color,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMD),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? AppStrings.get('get_started', lang)
                            : AppStrings.get('next', lang),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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
}

// ── Data class for each onboarding page
class _OnboardingPage {
  final String icon;
  final String titleKey;
  final String descKey;
  final Color color;

  const _OnboardingPage({
    required this.icon,
    required this.titleKey,
    required this.descKey,
    required this.color,
  });
}

// ── Widget for rendering each onboarding page
class _OnboardingPageWidget extends StatelessWidget {
  final _OnboardingPage page;
  final String lang;

  const _OnboardingPageWidget({required this.page, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Large icon
          // WHY emoji instead of image?
          // Emojis are universal, render on all Android versions, zero asset size.
          // For a low-storage phone, every KB counts.
          Text(
            page.icon,
            style: const TextStyle(fontSize: 120),
          ),

          const SizedBox(height: AppTheme.spaceXL),

          // Title
          Text(
            AppStrings.get(page.titleKey, lang),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppTheme.spaceMD),

          // Description
          Text(
            AppStrings.get(page.descKey, lang),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
