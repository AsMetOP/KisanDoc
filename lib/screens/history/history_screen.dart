// ══════════════════════════════════════════════════════════════
// history_screen.dart — Diagnosis History with Swipe-to-Delete
// ══════════════════════════════════════════════════════════════
//
// WHY SAVE HISTORY?
//   A farmer might diagnose the same field multiple times as disease progresses.
//   History shows: "Rice Blast — 3 weeks ago — mild → today → severe"
//   This tracking helps them see if treatment is working.
//
// WHY SWIPE-TO-DELETE?
//   Universal mobile UX pattern (popularized by iPhone's email app, 2007).
//   Farmers recognize this gesture even without reading "Delete".
//   It's faster than tapping a trash icon.
//
// WHY Dismissible widget?
//   Flutter's Dismissible handles the swipe animation and calls onDismissed
//   when the user completes the swipe. We then delete from Hive.
//   The key must be unique per item — we use the record ID.
//
// WHY ValueListenableBuilder?
//   Hive boxes expose a Listenable that fires when data changes.
//   ValueListenableBuilder rebuilds the list automatically when a record
//   is deleted or added — without us manually calling setState().
//   This is the "reactive data" pattern.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/app_provider.dart';
import '../../data/models/diagnosis_record.dart';
import '../../services/storage_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppProvider>().languageCode;
    final storage = context.read<StorageService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get('history', lang)),
        automaticallyImplyLeading: false,
        actions: [
          // Clear all button
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            tooltip: 'Clear All',
            onPressed: () => _confirmClearAll(context, storage, lang),
          ),
        ],
      ),
      // ValueListenableBuilder listens to Hive box changes
      body: ValueListenableBuilder(
        valueListenable: Hive.box<DiagnosisRecord>(StorageService.boxName)
            .listenable(),
        builder: (context, Box<DiagnosisRecord> box, _) {
          // Sort newest first
          final records = box.values.toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

          if (records.isEmpty) {
            return _EmptyState(lang: lang);
          }

          return Column(
            children: [
              // Record count header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD,
                  vertical: AppTheme.spaceSM,
                ),
                color: AppTheme.primaryGreenPale,
                child: Row(
                  children: [
                    const Icon(Icons.history_rounded,
                        color: AppTheme.primaryGreen, size: 18),
                    const SizedBox(width: AppTheme.spaceSM),
                    Text(
                      '${records.length} ${lang == 'or' ? 'ଫଳ' : lang == 'hi' ? 'परिणाम' : 'records'}',
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      AppStrings.get('swipe_to_delete', lang),
                      style: const TextStyle(
                        color: AppTheme.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: AppTheme.spaceSM),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return _HistoryCard(
                      record: record,
                      lang: lang,
                      onDelete: () => storage.deleteDiagnosis(record.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    StorageService storage,
    String lang,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          lang == 'or' ? 'ସମ୍ପୂର୍ଣ ଇତିହାସ ଡିଲ୍ଟ କରିବେ?' :
          lang == 'hi' ? 'सारा इतिहास हटाएं?' :
          'Delete all history?'
        ),
        content: Text(
          lang == 'or' ? 'ଏହି ପ୍ରକ୍ରିୟା ଫେରାଯାଇ ପାରିବ ନାହିଁ।' :
          lang == 'hi' ? 'यह वापस नहीं किया जा सकता।' :
          'This cannot be undone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.get('cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRed),
            child: Text(AppStrings.get('delete', lang)),
          ),
        ],
      ),
    );
    if (confirm == true) await storage.clearAll();
  }
}

// ── Individual history card with swipe-to-delete
class _HistoryCard extends StatelessWidget {
  final DiagnosisRecord record;
  final String lang;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.record,
    required this.lang,
    required this.onDelete,
  });

  Color get _severityColor {
    switch (record.severity) {
      case 'mild': return AppTheme.severityMild;
      case 'moderate': return AppTheme.severityModerate;
      case 'severe': return AppTheme.severitySevere;
      default: return AppTheme.textLight;
    }
  }

  String get _severityLabel {
    switch (record.severity) {
      case 'mild': return AppStrings.get('severity_mild', lang);
      case 'moderate': return AppStrings.get('severity_moderate', lang);
      case 'severe': return AppStrings.get('severity_severe', lang);
      default: return record.severity;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart, // Swipe left to delete

      // Red "DELETE" background revealed during swipe
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppTheme.spaceLG),
        color: AppTheme.accentRed,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 28),
            Text(
              'DELETE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),

      // Confirm before actually deleting
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(
              lang == 'or' ? 'ଏହି ଫଳ ଡିଲ୍ଟ କରିବେ?' :
              lang == 'hi' ? 'यह परिणाम हटाएं?' :
              'Delete this record?'
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppStrings.get('no', lang)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentRed),
                child: Text(AppStrings.get('yes', lang)),
              ),
            ],
          ),
        );
      },

      onDismissed: (_) => onDelete(),

      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMD,
          vertical: AppTheme.spaceXS,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMD),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: File(record.imagePath).existsSync()
                      ? Image.file(File(record.imagePath), fit: BoxFit.cover)
                      : Container(
                          color: AppTheme.primaryGreenPale,
                          child: const Icon(Icons.image,
                              color: AppTheme.primaryGreen, size: 32),
                        ),
                ),
              ),

              const SizedBox(width: AppTheme.spaceMD),

              // ── Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.diseaseName,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      record.formattedDate,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      record.cropType.toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.primaryGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceSM),
                    // Confidence bar
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: record.confidence,
                              backgroundColor: AppTheme.divider,
                              color: AppTheme.primaryGreen,
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spaceSM),
                        Text(
                          record.confidencePercent,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Severity badge
              Container(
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
                  _severityLabel,
                  style: TextStyle(
                    color: _severityColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state widget
class _EmptyState extends StatelessWidget {
  final String lang;
  const _EmptyState({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 96,
              color: AppTheme.primaryGreenLight,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Text(
              AppStrings.get('no_history', lang),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textMedium,
                    fontSize: 18,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
