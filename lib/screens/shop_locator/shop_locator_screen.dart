// ══════════════════════════════════════════════════════════════
// shop_locator_screen.dart — Agri Shop Finder + KVK Directory
// ══════════════════════════════════════════════════════════════
//
// TWO FEATURES IN ONE SCREEN:
//   1. "Find Agri Shop Near Me" → GPS → Google Maps query
//   2. KVK directory for all of Odisha → tap to call
//
// WHY GOOGLE MAPS INSTEAD OF IN-APP MAP?
//   Building an in-app map requires Google Maps SDK (~5MB), tile loading,
//   map rendering, marker management — massive complexity.
//   Google Maps is already on every Android phone.
//   We just need to DEEP LINK into it with a geo: URI or search URL.
//   Total code: ~10 lines. User gets the full power of Google Maps.
//   This is the "don't reinvent the wheel" principle.
//
// HOW GOOGLE MAPS DEEP LINK WORKS:
//   URL format: https://www.google.com/maps/search/?api=1&query=QUERY
//   Where QUERY = "agriculture+pesticide+shop+near+LAT,LNG"
//   Android/iOS intercept this URL and open Google Maps.
//   url_launcher package handles this cross-platform.
//
// WHY geolocator instead of just asking Google Maps for "near me"?
//   We want to pass exact coordinates for precision.
//   "Near me" in Maps depends on the user's own maps location setting.
//   Getting GPS coords ourselves guarantees accuracy.
//   Also useful for future features (distance calculation, weather API).
//
// PERMISSION FLOW:
//   1. Check if permission already granted → skip dialog
//   2. If not → show permission rationale to user
//   3. Request permission → if granted → get location
//   4. If denied → show message to enable in settings
//   This matches Android's recommended permission flow.

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../data/kvk_data.dart';

class ShopLocatorScreen extends StatefulWidget {
  const ShopLocatorScreen({super.key});

  @override
  State<ShopLocatorScreen> createState() => _ShopLocatorScreenState();
}

class _ShopLocatorScreenState extends State<ShopLocatorScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  // ── Find shops: get GPS then open Maps
  Future<void> _findNearbyShops() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Step 1: Check/request location permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _errorMessage =
              AppStrings.get('location_error', context.read<AppProvider>().languageCode));
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // WHY open app settings?
        // Once "don't ask again" is selected, we can't request again.
        // Only way is to guide user to phone Settings.
        await Geolocator.openAppSettings();
        return;
      }

      // Step 2: Get current position
      // WHY LocationAccuracy.high? We want precise GPS, not cell tower approximation.
      // High accuracy uses GPS chip — slightly more battery but much more precise.
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // Don't wait forever
      );

      // Step 3: Build Google Maps search URL
      // WHY URL encoding? Spaces in URLs break things → use + or %20
      final lat = position.latitude;
      final lng = position.longitude;
      final query = Uri.encodeComponent(
          'agriculture pesticide shop near $lat,$lng');
      final mapsUrl =
          'https://www.google.com/maps/search/?api=1&query=$query';

      // Step 4: Launch Google Maps
      final uri = Uri.parse(mapsUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: open in browser
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage =
            '${AppStrings.get('location_error', context.read<AppProvider>().languageCode)} ($e)');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _callKvk(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lang == 'or' ? 'ଦୋକାନ ଖୋଜ' :
          lang == 'hi' ? 'दुकान खोजें' :
          'Find Shops & Help'
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Find Agri Shop Button
            _FindShopCard(
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              lang: lang,
              onFind: _findNearbyShops,
            ),

            const SizedBox(height: AppTheme.spaceXL),

            // ── KVK Directory
            Text(
              AppStrings.get('kvk_offices', lang),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spaceSM),

            Text(
              lang == 'or'
                  ? 'ଓଡ଼ିଶାର ସ୍ୱୀକୃତ KVK — ମାଗଣା ଫସଲ ପରାମର୍ଶ'
                  : lang == 'hi'
                      ? 'ओडिशा के सरकारी KVK — मुफ्त फसल सलाह'
                      : 'Government KVK offices in Odisha — Free crop advisory',
              style: Theme.of(context).textTheme.bodySmall,
            ),

            const SizedBox(height: AppTheme.spaceSM),

            // KVK list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: KvkData.odishaKvks.length,
              itemBuilder: (context, index) {
                final kvk = KvkData.odishaKvks[index];
                return _KvkCard(
                  kvk: kvk,
                  lang: lang,
                  onCall: () => _callKvk(kvk['phone'] ?? ''),
                );
              },
            ),

            const SizedBox(height: AppTheme.spaceXL),
          ],
        ),
      ),
    );
  }
}

// ── Find Shop button card
class _FindShopCard extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final String lang;
  final VoidCallback onFind;

  const _FindShopCard({
    required this.isLoading,
    required this.errorMessage,
    required this.lang,
    required this.onFind,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.store_rounded, color: Colors.white, size: 64),
          const SizedBox(height: AppTheme.spaceMD),
          Text(
            AppStrings.get('find_agri_shop', lang),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            lang == 'or'
                ? 'GPS ବ୍ୟବହାର କରି ନିକଟ ଦୋକାନ ଖୋଜ'
                : lang == 'hi'
                    ? 'GPS से नज़दीकी दुकान खोजें'
                    : 'Uses GPS to find shops near your location',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceLG),

          // Button
          SizedBox(
            width: double.infinity,
            height: AppTheme.minTouchTarget + 8,
            child: ElevatedButton(
              onPressed: isLoading ? null : onFind,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryGreen,
                disabledBackgroundColor: Colors.white54,
              ),
              child: isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: AppTheme.spaceSM),
                        Text(AppStrings.get('getting_location', lang)),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.my_location_rounded, size: 24),
                        const SizedBox(width: AppTheme.spaceSM),
                        Text(
                          lang == 'or' ? 'ମ୍ୟାପ ଖୋଲ' :
                          lang == 'hi' ? 'मानचित्र खोलें' :
                          'Open in Maps',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          // Error message
          if (errorMessage != null) ...[
            const SizedBox(height: AppTheme.spaceMD),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceSM),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── KVK entry card
class _KvkCard extends StatelessWidget {
  final Map<String, String> kvk;
  final String lang;
  final VoidCallback onCall;

  const _KvkCard({
    required this.kvk,
    required this.lang,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceXS),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Row(
          children: [
            // District initial circle
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppTheme.primaryGreenPale,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  kvk['district']?.substring(0, 1) ?? '?',
                  style: const TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spaceMD),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kvk['district'] ?? '',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    kvk['name'] ?? '',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    kvk['phone'] ?? '',
                    style: const TextStyle(
                      color: AppTheme.accentBlue,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // Call button
            SizedBox(
              height: AppTheme.minTouchTarget,
              width: AppTheme.minTouchTarget,
              child: ElevatedButton(
                onPressed: onCall,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                ),
                child: const Icon(Icons.phone_rounded, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
