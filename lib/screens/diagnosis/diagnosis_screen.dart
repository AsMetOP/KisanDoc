// ══════════════════════════════════════════════════════════════
// diagnosis_screen.dart — The Heart of KisanDoc
// ══════════════════════════════════════════════════════════════
//
// THIS SCREEN:
//   1. Receives the image file from HomeScreen
//   2. Runs ML inference (MlService)
//   3. Runs severity analysis (SeverityService) in parallel
//   4. Looks up disease data from DiseaseDatabase
//   5. Displays disease name (3 languages), severity, treatment, cost
//   6. Offers voice readout via TtsService
//   7. Saves result to Hive (StorageService)
//
// WHY PARALLEL INFERENCE?
//   ML inference and severity analysis are INDEPENDENT tasks.
//   Running them sequentially: 400ms + 200ms = 600ms
//   Running them in parallel (Future.wait): max(400ms, 200ms) = 400ms
//   33% faster for free. Future.wait is Dart's way to run async tasks
//   concurrently on the same thread using the event loop.
//
// FLUTTER ARCHITECTURE NOTE:
//   This screen uses a FutureBuilder — a widget that builds its UI
//   based on the state of an async Future.
//   States: loading → done (success) → error
//   This is the standard Flutter pattern for async data.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../data/disease_database.dart';
import '../../data/models/diagnosis_record.dart';
import '../../services/ml_service.dart';
import '../../services/severity_service.dart';
import '../../services/tts_service.dart';
import '../../services/storage_service.dart';

class DiagnosisScreen extends StatefulWidget {
  final File imageFile;

  const DiagnosisScreen({super.key, required this.imageFile});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final MlService _mlService = MlService();
  final SeverityService _severityService = SeverityService();
  late Future<_DiagnosisData> _diagnosisFuture;
  bool _resultSaved = false;

  @override
  void initState() {
    super.initState();
    _diagnosisFuture = _runDiagnosis();
  }

  @override
  void dispose() {
    _mlService.dispose();
    super.dispose();
  }

  /// Core diagnosis pipeline
  Future<_DiagnosisData> _runDiagnosis() async {
    // Initialize ML service (loads the .tflite model from assets)
    await _mlService.initialize();

    // Run both tasks in PARALLEL using Future.wait
    // WHY not await each separately?
    // Severity analysis (color segmentation) doesn't need ML results.
    // They're independent → run simultaneously → faster UX.
    final results = await Future.wait([
      _mlService.diagnose(widget.imageFile),
      _severityService.estimateSeverity(widget.imageFile),
    ]);

    final diagnosisOutput = results[0] as DiagnosisOutput;
    final severityResult = results[1] as SeverityResult;

    // Look up disease data from database
    final diseaseId = diagnosisOutput.topResult.labelId;
    final diseaseData = DiseaseDatabase.getDisease(diseaseId);

    return _DiagnosisData(
      output: diagnosisOutput,
      severity: severityResult,
      diseaseData: diseaseData,
    );
  }

  Future<void> _saveResult(_DiagnosisData data, String lang) async {
    if (_resultSaved) return;
    _resultSaved = true;

    final storage = context.read<StorageService>();
    final diseaseData = data.diseaseData;

    if (diseaseData == null) return;

    final severityKey = data.severity.severity.label;
    final severityLevels = diseaseData['severity_levels'] as Map? ?? {};
    final severityInfo = (severityLevels[severityKey] as Map?)?.cast<String, dynamic>() ?? {};
    final treatment = severityInfo['treatment'] as String? ?? '';

    final record = DiagnosisRecord.fromResult(
      diseaseId: data.output.topResult.labelId,
      diseaseName: _getLocalName(diseaseData, lang),
      severity: severityKey,
      confidence: data.output.topResult.confidence,
      imagePath: widget.imageFile.path,
      cropType: (diseaseData['affected_crops'] as List?)?.first ?? 'unknown',
      treatmentGiven: treatment,
      languageCode: lang,
    );

    await storage.saveDiagnosis(record);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang == 'or'
              ? 'ଫଳ ସଞ୍ଚୟ ହୋଇଛି'
              : lang == 'hi'
                  ? 'परिणाम सहेजा गया'
                  : 'Result saved'),
          duration: const Duration(seconds: 2),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    }
  }

  String _getLocalName(Map diseaseData, String lang) {
    switch (lang) {
      case 'or': return diseaseData['odia_name'] ?? diseaseData['common_name'] ?? '';
      case 'hi': return diseaseData['hindi_name'] ?? diseaseData['common_name'] ?? '';
      default: return diseaseData['common_name'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get('diagnosis_result', lang)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FutureBuilder<_DiagnosisData>(
        future: _diagnosisFuture,
        builder: (context, snapshot) {
          // ── Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _LoadingView(lang: lang);
          }

          // ── Error state
          if (snapshot.hasError) {
            return _ErrorView(
              error: snapshot.error.toString(),
              lang: lang,
              onRetry: () {
                setState(() {
                  _diagnosisFuture = _runDiagnosis();
                });
              },
            );
          }

          // ── Success state
          final data = snapshot.data!;

          // Auto-save result
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _saveResult(data, lang);
          });

          return _DiagnosisResult(
            data: data,
            lang: lang,
            imageFile: widget.imageFile,
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// LOADING VIEW
// ──────────────────────────────────────────────────────────────
class _LoadingView extends StatelessWidget {
  final String lang;
  const _LoadingView({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLG),
          Text(
            AppStrings.get('analyzing', lang),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.primaryGreen,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            lang == 'or'
                ? 'AI ଅନ-ଡିଭାଇସ ଚଲୁଅଛି...'
                : lang == 'hi'
                    ? 'AI ऑन-डिवाइस चल रही है...'
                    : 'Running AI on-device...',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// ERROR VIEW
// ──────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String error;
  final String lang;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.error,
    required this.lang,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: AppTheme.accentRed),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              AppStrings.get('error', lang),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spaceLG),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppStrings.get('retry', lang)),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// DIAGNOSIS RESULT VIEW
// ──────────────────────────────────────────────────────────────
class _DiagnosisResult extends StatelessWidget {
  final _DiagnosisData data;
  final String lang;
  final File imageFile;

  const _DiagnosisResult({
    required this.data,
    required this.lang,
    required this.imageFile,
  });

  Color get _severityColor {
    switch (data.severity.severity) {
      case Severity.mild: return AppTheme.severityMild;
      case Severity.moderate: return AppTheme.severityModerate;
      case Severity.severe: return AppTheme.severitySevere;
    }
  }

  String _getLocalName(Map<String, dynamic> dd) {
    switch (lang) {
      case 'or': return dd['odia_name'] ?? dd['common_name'] ?? '';
      case 'hi': return dd['hindi_name'] ?? dd['common_name'] ?? '';
      default: return dd['common_name'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final diseaseData = data.diseaseData;

    // If disease not in database, show generic result
    if (diseaseData == null) {
      return _UnknownResult(lang: lang, confidence: data.output.topResult.confidence);
    }

    final severityKey = data.severity.severity.label;
    final severityLevels = diseaseData['severity_levels'] as Map? ?? {};
    final severityInfo = (severityLevels[severityKey] as Map?)?.cast<String, dynamic>() ?? {};

    // ── If low confidence, show multiple possibilities
    if (!data.output.isHighConfidence) {
      return _LowConfidenceResult(
        data: data,
        lang: lang,
        imageFile: imageFile,
      );
    }

    final tts = context.read<TtsService>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Photo
          _PhotoCard(imageFile: imageFile),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Disease Name Banner
          _DiseaseNameBanner(
            diseaseName: _getLocalName(diseaseData),
            englishName: diseaseData['common_name'] ?? '',
            odiaName: diseaseData['odia_name'] ?? '',
            hindiName: diseaseData['hindi_name'] ?? '',
            lang: lang,
            severityColor: _severityColor,
            confidence: data.output.topResult.confidence,
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Severity Badge
          _SeverityCard(
            severity: data.severity,
            severityColor: _severityColor,
            lang: lang,
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Cause & Symptoms
          _InfoCard(
            icon: Icons.help_outline_rounded,
            titleKey: 'what_caused_it',
            body: diseaseData['causes'] ?? '',
            lang: lang,
          ),
          const SizedBox(height: AppTheme.spaceSM),

          _InfoCard(
            icon: Icons.visibility_rounded,
            titleKey: 'symptoms',
            body: diseaseData['symptoms'] ?? '',
            lang: lang,
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Treatment Plan
          _TreatmentCard(
            severityInfo: severityInfo,
            severityColor: _severityColor,
            lang: lang,
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Organic Alternative
          if (diseaseData['organic_alternative'] != null) ...[
            _InfoCard(
              icon: Icons.eco_rounded,
              titleKey: 'organic_option',
              body: diseaseData['organic_alternative'] ?? '',
              lang: lang,
              iconColor: Colors.green,
            ),
            const SizedBox(height: AppTheme.spaceSM),
          ],

          // ── Prevention Tips
          _PreventionCard(
            tips: (diseaseData['prevention_tips'] as List?)?.cast<String>() ?? [],
            lang: lang,
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // ── Voice Readout Button
          _VoiceButton(
            onTap: () {
              final diseaseName = _getLocalName(diseaseData);
              final severityLabel = data.severity.severity.localizedLabel(lang);
              final treatment = severityInfo['treatment'] as String? ?? '';
              tts.speakDiagnosis(
                diseaseName: diseaseName,
                severity: severityLabel,
                treatment: treatment,
                languageCode: lang,
              );
            },
            lang: lang,
          ),

          const SizedBox(height: AppTheme.spaceXL),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// SUB-WIDGETS
// ──────────────────────────────────────────────────────────────

class _PhotoCard extends StatelessWidget {
  final File imageFile;
  const _PhotoCard({required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Image.file(imageFile, fit: BoxFit.cover),
      ),
    );
  }
}

class _DiseaseNameBanner extends StatelessWidget {
  final String diseaseName;
  final String englishName;
  final String odiaName;
  final String hindiName;
  final String lang;
  final Color severityColor;
  final double confidence;

  const _DiseaseNameBanner({
    required this.diseaseName,
    required this.englishName,
    required this.odiaName,
    required this.hindiName,
    required this.lang,
    required this.severityColor,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.get('disease_detected', lang),
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            diseaseName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          // Show all 3 language names (great for multilingual households)
          if (lang != 'en')
            Text(englishName,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
          if (lang != 'or')
            Text(odiaName,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
          if (lang != 'hi')
            Text(hindiName,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: AppTheme.spaceSM),
          // Confidence
          Row(
            children: [
              const Icon(Icons.speed_rounded, color: Colors.white60, size: 16),
              const SizedBox(width: 4),
              Text(
                '${AppStrings.get('confidence', lang)}: ${(confidence * 100).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeverityCard extends StatelessWidget {
  final SeverityResult severity;
  final Color severityColor;
  final String lang;

  const _SeverityCard({
    required this.severity,
    required this.severityColor,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: BoxDecoration(
        color: severityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: severityColor, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(
            severity.severity == Severity.severe
                ? Icons.warning_rounded
                : severity.severity == Severity.moderate
                    ? Icons.info_rounded
                    : Icons.check_circle_rounded,
            color: severityColor,
            size: 36,
          ),
          const SizedBox(width: AppTheme.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('severity', lang),
                  style: TextStyle(color: severityColor, fontSize: 12),
                ),
                Text(
                  severity.severity.localizedLabel(lang),
                  style: TextStyle(
                    color: severityColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          // Area affected pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: severityColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              severity.diseasedPercent,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String titleKey;
  final String body;
  final String lang;
  final Color iconColor;

  const _InfoCard({
    required this.icon,
    required this.titleKey,
    required this.body,
    required this.lang,
    this.iconColor = AppTheme.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: AppTheme.spaceSM),
                Text(
                  AppStrings.get(titleKey, lang),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  final Map severityInfo;
  final Color severityColor;
  final String lang;

  const _TreatmentCard({
    required this.severityInfo,
    required this.severityColor,
    required this.lang,
  });

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textMedium,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final treatment = severityInfo['treatment'] as String? ?? '';
    final pesticide = severityInfo['pesticide_name'] as String? ?? '';
    final dosage = severityInfo['dosage'] as String? ?? '';
    final frequency = severityInfo['frequency'] as String? ?? '';
    final sprayTime = severityInfo['spray_time'] as String? ?? '';
    final cost = severityInfo['cost_per_acre_inr'];
    final emergency = severityInfo['emergency_action'] as String?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medical_services_rounded,
                    color: severityColor, size: 22),
                const SizedBox(width: AppTheme.spaceSM),
                Text(
                  AppStrings.get('treatment', lang),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),
            const Divider(),
            const SizedBox(height: AppTheme.spaceXS),

            // Treatment description
            Text(treatment,
                style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textDark,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: AppTheme.spaceMD),

            // Pesticide details
            if (pesticide.isNotEmpty && pesticide != 'None required') ...[
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreenPale,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Column(
                  children: [
                    _row(context, '💊 Pesticide', pesticide),
                    _row(context, '⚗️ Dosage', dosage),
                    _row(context, 'Frequency', frequency),
                    _row(context, 'Spray Time', sprayTime),
                    if (cost != null)
                      _row(context, '💰 Cost/Acre', '₹$cost'),
                  ],
                ),
              ),
            ],

            // Emergency action (for severe cases)
            if (emergency != null && emergency.isNotEmpty) ...[
              const SizedBox(height: AppTheme.spaceMD),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSM),
                decoration: BoxDecoration(
                  color: AppTheme.accentRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  border: Border.all(color: AppTheme.accentRed),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_rounded,
                        color: AppTheme.accentRed, size: 20),
                    const SizedBox(width: AppTheme.spaceSM),
                    Expanded(
                      child: Text(
                        emergency,
                        style: const TextStyle(
                          color: AppTheme.accentRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreventionCard extends StatelessWidget {
  final List<String> tips;
  final String lang;

  const _PreventionCard({required this.tips, required this.lang});

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shield_rounded,
                    color: AppTheme.primaryGreen, size: 22),
                const SizedBox(width: AppTheme.spaceSM),
                Text(
                  AppStrings.get('prevention', lang),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSM),
            ...tips.map((tip) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  ',
                          style: TextStyle(
                              color: AppTheme.primaryGreen, fontSize: 16)),
                      Expanded(
                        child: Text(tip,
                            style: const TextStyle(
                                fontSize: 14, color: AppTheme.textDark)),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  final VoidCallback onTap;
  final String lang;

  const _VoiceButton({required this.onTap, required this.lang});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppTheme.minTouchTarget + 8,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.volume_up_rounded, size: 28),
        label: Text(
          AppStrings.get('listen', lang),
          style: const TextStyle(fontSize: 20),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentBlue,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// ── Low confidence: show top 3 alternatives
class _LowConfidenceResult extends StatelessWidget {
  final _DiagnosisData data;
  final String lang;
  final File imageFile;

  const _LowConfidenceResult({
    required this.data,
    required this.lang,
    required this.imageFile,
  });

  String _localName(String diseaseId, String lang) {
    final d = DiseaseDatabase.getDisease(diseaseId);
    if (d == null) return diseaseId;
    switch (lang) {
      case 'or': return d['odia_name'] ?? d['common_name'] ?? diseaseId;
      case 'hi': return d['hindi_name'] ?? d['common_name'] ?? diseaseId;
      default: return d['common_name'] ?? diseaseId;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.file(imageFile, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMD),

          // Low confidence warning
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              color: AppTheme.accentAmber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              border: Border.all(color: AppTheme.accentAmber),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_rounded,
                    color: AppTheme.accentAmber, size: 28),
                const SizedBox(width: AppTheme.spaceSM),
                Expanded(
                  child: Text(
                    AppStrings.get('please_take_closer_photo', lang),
                    style: const TextStyle(
                        color: AppTheme.accentAmber, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceMD),

          Text(
            AppStrings.get('multiple_possibilities', lang),
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: AppTheme.spaceSM),

          // Top 3 possibilities
          ...data.output.topAlternatives.map((result) {
            final diseaseData = DiseaseDatabase.getDisease(result.labelId);
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(AppTheme.spaceMD),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreenPale,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#${result.rank}',
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                title: Text(_localName(result.labelId, lang)),
                subtitle: diseaseData != null
                    ? Text(
                        diseaseData['common_name'] ?? result.labelId,
                        style: const TextStyle(color: AppTheme.textLight),
                      )
                    : null,
                trailing: Text(
                  result.confidencePercent,
                  style: const TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UnknownResult extends StatelessWidget {
  final String lang;
  final double confidence;

  const _UnknownResult({required this.lang, required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.help_outline, size: 80, color: AppTheme.textLight),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              lang == 'or'
                  ? 'ରୋଗ ଚିହ୍ନଟ ହେଲା ନାହିଁ'
                  : lang == 'hi'
                      ? 'रोग पहचान नहीं हो सका'
                      : 'Disease not recognized',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spaceLG),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.get('retry', lang)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Data container for diagnosis pipeline results
class _DiagnosisData {
  final DiagnosisOutput output;
  final SeverityResult severity;
  final Map<String, dynamic>? diseaseData;

  const _DiagnosisData({
    required this.output,
    required this.severity,
    required this.diseaseData,
  });
}