import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Architectural contract defining the offline-first repository boundary for Hosil Farm.
/// Conforms to docs/07_offline_strategy.md §2.
/// In Phase 7, this port will be backed by a local SQLite / Drift database and outbox sync engine.
abstract class FarmOfflineRepositoryPort {
  /// Retrieves locally cached farm memberships.
  Future<List<Map<String, dynamic>>> getFarms();

  /// Retrieves fields for the given farm.
  Future<List<Map<String, dynamic>>> getFields(String farmId);

  /// Retrieves active crop cycles for a field.
  Future<List<Map<String, dynamic>>> getCropCycles(String fieldId);

  /// Queues a daily farm activity (irrigation, fertilization, treatment, harvest)
  /// locally in the Drift outbox with a client-generated UUID idempotency key.
  Future<String> recordDailyActivity(Map<String, dynamic> activityDraft);

  /// Returns the current synchronization status and count of pending mutations.
  Future<(SyncStatus status, int pendingCount)> getSyncStatus();

  /// Retrieves cached weather snapshot for the farm coordinates.
  Future<Map<String, dynamic>?> getCachedWeather(String farmId);
}

/// Baseline development implementation returning honest zero-state until local Drift is provisioned.
class BaselineFarmOfflineRepository implements FarmOfflineRepositoryPort {
  @override
  Future<List<Map<String, dynamic>>> getFarms() async => const [];

  @override
  Future<List<Map<String, dynamic>>> getFields(String farmId) async => const [];

  @override
  Future<List<Map<String, dynamic>>> getCropCycles(String fieldId) async => const [];

  @override
  Future<String> recordDailyActivity(Map<String, dynamic> activityDraft) async {
    return 'act-${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<(SyncStatus status, int pendingCount)> getSyncStatus() async {
    return (SyncStatus.synced, 0);
  }

  @override
  Future<Map<String, dynamic>?> getCachedWeather(String farmId) async => null;
}
