import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'core/providers/app_provider.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/shop_locator/shop_locator_screen.dart';
import 'screens/settings/settings_screen.dart';

class KisanDocApp extends StatefulWidget {
  const KisanDocApp({super.key});

  @override
  State<KisanDocApp> createState() => _KisanDocAppState();
}

class _KisanDocAppState extends State<KisanDocApp> {
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasLaunched = prefs.getBool('has_launched') ?? false;
    if (mounted) {
      setState(() {
        _showOnboarding = !hasLaunched;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        return MaterialApp(
          title: 'KisanDoc',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: Locale(appProvider.languageCode),
          home: _showOnboarding ? const OnboardingScreen() : const HomeScreen(),
          routes: {
            AppRoutes.history: (_) => const HistoryScreen(),
            AppRoutes.shopLocator: (_) => const ShopLocatorScreen(),
            AppRoutes.settings: (_) => const SettingsScreen(),
            AppRoutes.onboarding: (_) => const OnboardingScreen(),
          },
        );
      },
    );
  }
}

class AppRoutes {
  static const String home = '/';
  static const String diagnosis = '/diagnosis';
  static const String history = '/history';
  static const String shopLocator = '/shop-locator';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
}

