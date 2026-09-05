/// Where the sync engine currently stands, as surfaced in Settings.
enum SyncPhase {
  /// Free tier — sync is premium, so nothing is attempted at all (§6.1).
  disabled,
  idle,
  syncing,

  /// Ten consecutive failures. Settings shows this alongside a "Report a
  /// problem" affordance that prefills a feedback ticket (§6.2, §14).
  failing,
}

/// Immutable snapshot of sync health.
final class SyncStatus {
  const SyncStatus({
    this.phase = SyncPhase.disabled,
    this.pendingOperations = 0,
    this.consecutiveFailures = 0,
    this.lastSyncAt,
    this.lastError,
  });

  final SyncPhase phase;

  /// Outbox depth, reported as an analytics event and shown in the admin
  /// quality view (§20).
  final int pendingOperations;
  final int consecutiveFailures;
  final DateTime? lastSyncAt;
  final String? lastError;

  /// After this many consecutive failures we stop pretending it is fine and
  /// tell the user (§6.2).
  static const int failureThreshold = 10;

  bool get needsAttention => consecutiveFailures >= failureThreshold;

  SyncStatus copyWith({
    SyncPhase? phase,
    int? pendingOperations,
    int? consecutiveFailures,
    DateTime? lastSyncAt,
    String? lastError,
    bool clearError = false,
  }) => SyncStatus(
    phase: phase ?? this.phase,
    pendingOperations: pendingOperations ?? this.pendingOperations,
    consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    lastError: clearError ? null : (lastError ?? this.lastError),
  );
}

/// Exponential backoff for a failed outbox operation: 2s → 4s → … → 5min cap.
///
/// Operations are retried indefinitely and never silently dropped (§6.2).
Duration outboxBackoff(int attempts) {
  const cap = Duration(minutes: 5);
  if (attempts <= 0) return Duration.zero;
  // 1 << 30 seconds already exceeds the cap, so clamp the shift to keep the
  // arithmetic inside a 32-bit-safe range on every platform.
  final shift = attempts > 10 ? 10 : attempts;
  final delay = Duration(seconds: 1 << shift);
  return delay > cap ? cap : delay;
}
