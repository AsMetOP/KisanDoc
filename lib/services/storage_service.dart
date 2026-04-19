// ══════════════════════════════════════════════════════════════
// storage_service.dart — Local Data Persistence (Hive)
// ══════════════════════════════════════════════════════════════
//
// WHY Hive over SQLite?
//   SQLite: Relational DB, needs SQL, good for complex queries
//   Hive:   Key-value NoSQL, pure Dart, 2-4x faster for simple operations
//
//   For KisanDoc, we only need:
//   - Save a diagnosis
//   - Get all diagnoses (sorted by date)
//   - Delete a diagnosis
//   No complex JOINs, no transactions. Hive is perfect.
//
// WHY NOT Firebase Firestore?
//   Offline-first requirement. Firestore needs internet for sync.
//   Hive is local-only — works in fields with no signal.
//
// HIVE CONCEPTS:
//   Box = "table" (but it's actually a file on disk)
//   Key = unique identifier for a record
//   Value = the stored object (DiagnosisRecord)
//
//   Hive stores everything in ~/.hive/boxName.hive
//   It's memory-mapped for fast access — essentially RAM speed for reads.

import 'package:hive/hive.dart';
import '../data/models/diagnosis_record.dart';

class StorageService {
  // WHY a static constant for the box name?
  // Used in main.dart (to open the box) and here (to access it).
  // A typo in one place would cause a runtime crash — centralizing prevents this.
  static const String boxName = 'diagnoses';

  /// Get the open Hive box
  /// WHY this getter pattern? The box must be opened before use.
  /// We opened it in main.dart. This getter retrieves the already-open box.
  Box<DiagnosisRecord> get _box => Hive.box<DiagnosisRecord>(boxName);

  // ──────────────────────────────────────────────────────────────
  // CREATE
  // ──────────────────────────────────────────────────────────────

  /// Save a diagnosis record
  /// Returns the key (ID) of the saved record
  Future<String> saveDiagnosis(DiagnosisRecord record) async {
    // WHY use record.id as key?
    // Hive auto-generates integer keys (0, 1, 2...) if you use .add().
    // By using put(record.id, record), we use our timestamp-based ID.
    // This lets us look up records by ID directly — O(1) lookup.
    await _box.put(record.id, record);
    return record.id;
  }

  // ──────────────────────────────────────────────────────────────
  // READ
  // ──────────────────────────────────────────────────────────────

  /// Get all diagnoses, sorted by timestamp (newest first)
  List<DiagnosisRecord> getAllDiagnoses() {
    final records = _box.values.toList();

    // WHY sort in the service? Hive doesn't have built-in sorting.
    // We sort descending by timestamp so history shows newest first.
    records.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return records;
  }

  /// Get a single diagnosis by ID
  DiagnosisRecord? getDiagnosis(String id) {
    return _box.get(id);
  }

  /// Get count of saved diagnoses
  int get count => _box.length;

  // ──────────────────────────────────────────────────────────────
  // DELETE
  // ──────────────────────────────────────────────────────────────

  /// Delete a diagnosis by ID
  Future<void> deleteDiagnosis(String id) async {
    await _box.delete(id);
  }

  /// Delete all diagnoses (clear history)
  Future<void> clearAll() async {
    await _box.clear();
  }

  // ──────────────────────────────────────────────────────────────
  // UTILITY
  // ──────────────────────────────────────────────────────────────

  /// Check if any diagnoses exist
  bool get isEmpty => _box.isEmpty;

  /// Get recent diagnoses (last N)
  List<DiagnosisRecord> getRecent({int limit = 5}) {
    return getAllDiagnoses().take(limit).toList();
  }
}
