// ══════════════════════════════════════════════════════════════
// settings_screen.dart — Language + App Info
// ══════════════════════════════════════════════════════════════
//
// WHY IS LANGUAGE THE MOST IMPORTANT SETTING?
//   This app serves speakers of 3 languages.
//   Getting it wrong means the farmer reads a language they struggle with.
//   The language selector MUST be prominent, not buried.
//   We show it as large tappable cards — impossible to miss.
//
// PSYCHOLOGY OF CHOICE:
//   Too many options = paralysis (Barry Schwartz's "Paradox of Choice")
//   3 languages = exactly enough choices. Simple.
//   We show the language name IN THAT LANGUAGE:
//     English shows "English"
//     Hindi shows "हिन्दी" (not "Hindi")
//     Odia shows "ଓଡ଼ିଆ" (not "Odia")
//   Why? So a speaker of that language can find their language even
//   if they can't read the other languages. Critical for low-literacy UX.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../services/tts_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get('settings', lang)),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Language Section
            _SectionHeader(
              icon: Icons.language_rounded,
              title: AppStrings.get('select_language', lang),
            ),
            const SizedBox(height: AppTheme.spaceMD),

            // Language cards
            _LanguageCard(
              languageCode: 'en',
              nativeName: 'English',
              localizedName: 'English',
              flag: '🇬🇧',
              currentLang: lang,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            _LanguageCard(
              languageCode: 'hi',
              nativeName: 'हिन्दी',
              localizedName: 'Hindi',
              flag: '🇮🇳',
              currentLang: lang,
            ),
            const SizedBox(height: AppTheme.spaceSM),
            _LanguageCard(
              languageCode: 'or',
              nativeName: 'ଓଡ଼ିଆ',
              localizedName: 'Odia',
              flag: '🌾',
              currentLang: lang,
            ),

            const SizedBox(height: AppTheme.spaceXL),

            // ── Voice/TTS Section
            _SectionHeader(
              icon: Icons.volume_up_rounded,
              title: lang == 'or' ? 'ସ୍ୱର ପ୍ରୟୋଗ' :
                     lang == 'hi' ? 'आवाज़ टेस्ट' :
                     'Voice Test',
            ),
            const SizedBox(height: AppTheme.spaceSM),
            _VoiceTestButton(lang: lang),

            const SizedBox(height: AppTheme.spaceXL),

            // ── About Section
            _SectionHeader(
              icon: Icons.info_rounded,
              title: AppStrings.get('about', lang),
            ),
            const SizedBox(height: AppTheme.spaceSM),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🌾', style: TextStyle(fontSize: 40)),
                        const SizedBox(width: AppTheme.spaceMD),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'KisanDoc',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: AppTheme.primaryGreen),
                            ),
                            const Text(
                              'Version 1.0.0',
                              style: TextStyle(
                                  color: AppTheme.textLight, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceMD),
                    Text(
                      AppStrings.get('about_text', lang),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTheme.spaceMD),
                    const Divider(),
                    const SizedBox(height: AppTheme.spaceSM),
                    _AboutRow(
                        label: 'Data Source',
                        value: 'ICAR, NIPHM, CICR Guidelines'),
                    _AboutRow(label: 'ML Model', value: 'MobileNetV2 (TFLite)'),
                    _AboutRow(
                        label: 'Dataset',
                        value: 'PlantVillage + ICAR India'),
                    _AboutRow(
                        label: 'Languages', value: 'English, Hindi, Odia'),
                    _AboutRow(label: 'Works Offline', value: '✓ Yes'),
                    _AboutRow(label: 'Target Device', value: 'Android 8+, 2GB RAM'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spaceXL),

            // ── Disclaimer
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                border: Border.all(color: AppTheme.accentAmber.withOpacity(0.3)),
              ),
              child: Text(
                lang == 'or'
                    ? '⚠️ KisanDoc ଏকଟି ସହାୟକ ଉପକରଣ। ଗୁରୁତ୍ୱପୂର୍ଣ ଫସଲ ରୋଗ ପାଇଁ ସ୍ଥାନୀୟ KVK ବା କୃଷି ଅଧିକାରୀଙ୍କ ସାଥେ ଯୋଗ କରନ୍ତୁ।'
                    : lang == 'hi'
                        ? '⚠️ KisanDoc एक सहायक उपकरण है। गंभीर फसल रोग के लिए स्थानीय KVK या कृषि अधिकारी से मिलें।'
                        : '⚠️ KisanDoc is a decision-support tool. For serious crop diseases, consult your local KVK or agriculture officer.',
                style: const TextStyle(
                  color: AppTheme.textMedium,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spaceXL),
          ],
        ),
      ),
    );
  }
}

// ── Language selection card
class _LanguageCard extends StatelessWidget {
  final String languageCode;
  final String nativeName;
  final String localizedName;
  final String flag;
  final String currentLang;

  const _LanguageCard({
    required this.languageCode,
    required this.nativeName,
    required this.localizedName,
    required this.flag,
    required this.currentLang,
  });

  bool get _isSelected => currentLang == languageCode;

  @override
  Widget build(BuildContext context) {
    final appProvider = context.read<AppProvider>();
    final tts = context.read<TtsService>();

    return InkWell(
      onTap: () async {
        await appProvider.setLanguage(languageCode);
        await tts.updateLanguage(languageCode);
      },
      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceMD,
        ),
        decoration: BoxDecoration(
          color: _isSelected ? AppTheme.primaryGreenPale : AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          border: Border.all(
            color: _isSelected ? AppTheme.primaryGreen : AppTheme.divider,
            width: _isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: AppTheme.spaceMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nativeName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _isSelected
                          ? AppTheme.primaryGreen
                          : AppTheme.textDark,
                    ),
                  ),
                  Text(
                    localizedName,
                    style: const TextStyle(
                        color: AppTheme.textLight, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (_isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.primaryGreen, size: 28),
          ],
        ),
      ),
    );
  }
}

// ── Voice test button
class _VoiceTestButton extends StatelessWidget {
  final String lang;
  const _VoiceTestButton({required this.lang});

  String get _testText {
    switch (lang) {
      case 'or': return 'ନମସ୍କାର! ମୁଁ KisanDoc। ମୁଁ ଆପଣଙ୍କ ଫସଲ ଡାକ୍ତର।';
      case 'hi': return 'नमस्ते! मैं KisanDoc हूँ। मैं आपकी फसल का डॉक्टर हूँ।';
      default: return 'Hello! I am KisanDoc, your crop doctor.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tts = context.read<TtsService>();

    return OutlinedButton.icon(
      onPressed: () async {
        await tts.initialize(lang);
        await tts.speak(_testText, languageCode: lang);
      },
      icon: const Icon(Icons.play_circle_rounded),
      label: Text(
        lang == 'or' ? 'ସ୍ୱର ପ୍ରୟୋଗ' :
        lang == 'hi' ? 'आवाज़ टेस्ट करें' :
        'Test Voice',
      ),
    );
  }
}

// ── Section header
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 24),
        const SizedBox(width: AppTheme.spaceSM),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}

// ── About info row
class _AboutRow extends StatelessWidget {
  final String label;
  final String value;

  const _AboutRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppTheme.textDark, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
