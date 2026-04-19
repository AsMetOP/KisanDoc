// ══════════════════════════════════════════════════════════════
// diagnosis_record.dart — Data Model for Stored Diagnoses
// ══════════════════════════════════════════════════════════════
//
// WHY annotate with @HiveType / @HiveField?
//   Hive stores data in binary format (like a compact file format).
//   It needs to know WHICH FIELD IS WHICH when reading/writing.
//   @HiveType(typeId: 0) — assigns a unique ID to this class
//   @HiveField(0), @HiveField(1)... — assigns IDs to each field
//   These IDs are used in the binary file — NEVER CHANGE THEM
//   once data is stored, or you'll corrupt old records.
//
// WHY NOT store the full disease data here?
//   We only store the disease_id. When we display history,
//   we look up the full data from DiseaseDatabase using the ID.
//   This is "normalization" — store IDs, not duplicated data.
//   Benefits: smaller storage, and disease data can be updated
//   in the database without migrating old history records.
//
// AFTER CREATING THIS FILE, run:
//   flutter pub run build_runner build --delete-conflicting-outputs
// This generates diagnosis_record.g.dart (the actual adapter code).

import 'package:hive/hive.dart';

// WHY part directive?
// The generated adapter code lives in diagnosis_record.g.dart.
// 'part' tells Dart "this file is part of this library."
// The generator writes the adapter class there.
part 'diagnosis_record.g.dart';

@HiveType(typeId: 0)
class DiagnosisRecord extends HiveObject {
  @HiveField(0)
  final String id; // Unique ID (timestamp-based UUID)

  @HiveField(1)
  final String diseaseId; // Key into DiseaseDatabase

  @HiveField(2)
  final String diseaseName; // Cached name (in case DB changes)

  @HiveField(3)
  final String severity; // 'mild', 'moderate', or 'severe'

  @HiveField(4)
  final double confidence; // 0.0 to 1.0 (e.g., 0.87 = 87%)

  @HiveField(5)
  final String imagePath; // Path to saved image file on device

  @HiveField(6)
  final DateTime timestamp; // When was this diagnosis made

  @HiveField(7)
  final String cropType; // 'rice', 'wheat', 'tomato', etc.

  @HiveField(8)
  final String treatmentGiven; // What treatment was shown (cached)

  @HiveField(9)
  final String languageCode; // Which language was active during diagnosis

  DiagnosisRecord({
    required this.id,
    required this.diseaseId,
    required this.diseaseName,
    required this.severity,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
    required this.cropType,
    required this.treatmentGiven,
    required this.languageCode,
  });

  /// Factory constructor from ML result
  /// WHY factory? It's a design pattern for named constructors that
  /// may not always create a new instance (can return cached ones).
  /// Here we use it for semantic clarity: "create from ML result."
  factory DiagnosisRecord.fromResult({
    required String diseaseId,
    required String diseaseName,
    required String severity,
    required double confidence,
    required String imagePath,
    required String cropType,
    required String treatmentGiven,
    required String languageCode,
  }) {
    return DiagnosisRecord(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      diseaseId: diseaseId,
      diseaseName: diseaseName,
      severity: severity,
      confidence: confidence,
      imagePath: imagePath,
      timestamp: DateTime.now(),
      cropType: cropType,
      treatmentGiven: treatmentGiven,
      languageCode: languageCode,
    );
  }

  /// Format confidence as percentage string
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(0)}%';

  /// Format timestamp as readable date
  String get formattedDate {
    final d = timestamp;
    return '${d.day}/${d.month}/${d.year}';
  }
}
