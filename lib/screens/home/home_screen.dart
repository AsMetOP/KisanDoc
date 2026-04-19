// ══════════════════════════════════════════════════════════════
// home_screen.dart — Main Landing Screen
// ══════════════════════════════════════════════════════════════
//
// UX DECISIONS:
//   - Two massive buttons: CAMERA and GALLERY (primary actions)
//   - Minimum 56px touch targets (larger than Material spec)
//   - Green gradient header with app name in local language
//   - Recent diagnoses shown below (motivates continued use)
//   - Bottom nav for History, Shop, Settings
//
// WHY CAMERA AND GALLERY BOTH?
//   Camera: Farmer is in the field RIGHT NOW, take photo immediately
//   Gallery: Farmer took photo yesterday, wants to look it up later
//   Supporting both use cases doubles the app's utility.
//
// WHY IMAGE_PICKER PACKAGE?
//   Accessing camera/gallery on Android requires:
//   1. Declare permissions in AndroidManifest.xml
//   2. Request runtime permission (Android 6+)
//   3. Launch camera intent and receive result
//   4. Handle the returned file path
//   image_picker abstracts ALL of this into 2 lines of code.
//   Without it, we'd write 200+ lines of platform-specific code.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../services/storage_service.dart';
import '../../data/models/diagnosis_record.dart';
import '../diagnosis/diagnosis_screen.dart';
import '../history/history_screen.dart';
import '../shop_locator/shop_locator_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  int _currentNavIndex = 0;
  bool _isPickingImage = false;

  // WHY list of pages instead of Navigator.push?
  // For bottom nav apps, keeping all pages alive in memory provides
  // faster switching and preserves scroll positions.
  // This is the "IndexedStack" pattern.
  final List<Widget> _pages = const [
    _HomeContent(),
    HistoryScreen(),
    ShopLocatorScreen(),
    SettingsScreen(),
  ];

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return; // Prevent double-tap

    setState(() => _isPickingImage = true);

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        // WHY limit image quality and size?
        // Farmers use old phones with limited storage.
        // We don't need 4K photos — 224x224 is what the model sees.
        // But we do need enough resolution for severity color analysis (128x128).
        // 1024px max width balances quality vs storage.
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85, // 85% JPEG quality — excellent for our needs
      );

      if (pickedFile != null && mounted) {
        final imageFile = File(pickedFile.path);

        // Navigate to diagnosis screen, passing the image
        // WHY Navigator.push with arguments?
        // DiagnosisScreen needs the image file to run inference.
        // We pass it as a constructor argument — explicit and type-safe.
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DiagnosisScreen(imageFile: imageFile),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps all pages in memory (faster tab switching)
      // but only shows the current index.
      body: IndexedStack(
        index: _currentNavIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;

    return BottomNavigationBar(
      currentIndex: _currentNavIndex,
      onTap: (index) {
        setState(() => _currentNavIndex = index);
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_rounded),
          label: AppStrings.get('app_name', lang),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.history_rounded),
          label: AppStrings.get('history', lang),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.store_rounded),
          label: AppStrings.get('find_agri_shop', lang).split(' ').first,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.settings_rounded),
          label: AppStrings.get('settings', lang),
        ),
      ],
    );
  }
}

// ── The actual home content (separated for IndexedStack)
class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;
    final storage = context.read<StorageService>();

    return Scaffold(
      body: CustomScrollView(
        // WHY CustomScrollView + SliverAppBar?
        // A regular AppBar is fixed at the top.
        // SliverAppBar scrolls with content, then "snaps" to a compact form.
        // This maximizes screen space on small phones while keeping the
        // app name visible.
        slivers: [
          // ── Header
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryGreen,
                      Color(0xFF2E7D32),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceMD),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.get('app_name', lang),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          AppStrings.get('app_tagline', lang),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppTheme.spaceSM),

                  // ── Primary Action: CAMERA
                  _ActionButton(
                    icon: Icons.camera_alt_rounded,
                    label: AppStrings.get('take_photo', lang),
                    onTap: () => context
                        .findAncestorStateOfType<_HomeScreenState>()
                        ?._pickImage(ImageSource.camera),
                    isPrimary: true,
                  ),

                  const SizedBox(height: AppTheme.spaceMD),

                  // ── Secondary Action: GALLERY
                  _ActionButton(
                    icon: Icons.photo_library_rounded,
                    label: AppStrings.get('upload_from_gallery', lang),
                    onTap: () => context
                        .findAncestorStateOfType<_HomeScreenState>()
                        ?._pickImage(ImageSource.gallery),
                    isPrimary: false,
                  ),

                  const SizedBox(height: AppTheme.spaceXL),

                  // ── Recent Diagnoses
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.get('recent_diagnoses', lang),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spaceSM),

                  // Recent records
                  _RecentDiagnoses(storage: storage, lang: lang),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Large action button (Camera / Gallery)
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 80, // Large touch target for rough hands
      child: isPrimary
          ? ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 32),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 28),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
    );
  }
}

/// Recent diagnoses list widget
class _RecentDiagnoses extends StatelessWidget {
  final StorageService storage;
  final String lang;

  const _RecentDiagnoses({required this.storage, required this.lang});

  @override
  Widget build(BuildContext context) {
    final recent = storage.getRecent(limit: 3);

    if (recent.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceXL),
          child: Column(
            children: [
              const Icon(
                Icons.eco_rounded,
                size: 64,
                color: AppTheme.primaryGreenLight,
              ),
              const SizedBox(height: AppTheme.spaceMD),
              Text(
                AppStrings.get('no_history', lang),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textMedium,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: recent
          .map((record) => _DiagnosisCard(record: record, lang: lang))
          .toList(),
    );
  }
}

/// Compact diagnosis card for home screen
class _DiagnosisCard extends StatelessWidget {
  final DiagnosisRecord record;
  final String lang;

  const _DiagnosisCard({required this.record, required this.lang});

  Color get _severityColor {
    switch (record.severity) {
      case 'mild': return AppTheme.severityMild;
      case 'moderate': return AppTheme.severityModerate;
      case 'severe': return AppTheme.severitySevere;
      default: return AppTheme.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceSM,
        ),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          child: SizedBox(
            width: 56,
            height: 56,
            child: File(record.imagePath).existsSync()
                ? Image.file(
                    File(record.imagePath),
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppTheme.primaryGreenPale,
                    child: const Icon(Icons.image, color: AppTheme.primaryGreen),
                  ),
          ),
        ),
        title: Text(
          record.diseaseName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          record.formattedDate,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spaceSM,
            vertical: AppTheme.spaceXS,
          ),
          decoration: BoxDecoration(
            color: _severityColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            border: Border.all(color: _severityColor),
          ),
          child: Text(
            record.severity.toUpperCase(),
            style: TextStyle(
              color: _severityColor,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
