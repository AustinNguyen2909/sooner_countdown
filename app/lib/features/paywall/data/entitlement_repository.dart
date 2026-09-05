import 'dart:async';

import '../../../core/result/result.dart';
import '../domain/entitlement.dart';
import 'entitlement_service.dart';

/// Single source of truth for entitlement as far as the UI is concerned.
///
/// Holds the last known value so a gate check never awaits, which matters
/// because gates are read during build. Starts pessimistic: an unknown
/// entitlement is treated as free, so we never hand out a paid feature we
/// cannot confirm (technical-design.md §13.1).
final class EntitlementRepository {
  EntitlementRepository(this._service);

  final EntitlementService _service;

  final _controller = StreamController<Entitlement>.broadcast();
  Entitlement _current = const Entitlement.free();
  StreamSubscription<Entitlement>? _subscription;

  Entitlement get current => _current;
  bool get hasPremium => _current.isPremium;
  Stream<Entitlement> get changes => _controller.stream;

  /// Configures the SDK and starts listening. Safe to call again after the user
  /// upgrades from an anonymous session to a permanent identity.
  Future<Result<void>> start({required String? supabaseUid}) async {
    final configured = await _service.configure(supabaseUid: supabaseUid);
    if (configured case Err<void>()) return configured;

    final currentResult = await _service.current();
    if (currentResult case Ok<Entitlement>(:final value)) _emit(value);

    await _subscription?.cancel();
    _subscription = _service.watch().listen(_emit);
    return const Result.ok(null);
  }

  /// Linking an anonymous session to a permanent identity preserves the uid, so
  /// existing purchases carry over (§11.1).
  Future<void> identify(String supabaseUid) async {
    await _service.identify(supabaseUid);
    final result = await _service.current();
    if (result case Ok<Entitlement>(:final value)) _emit(value);
  }

  Future<Result<Entitlement>> restore() async {
    final result = await _service.restore();
    if (result case Ok<Entitlement>(:final value)) _emit(value);
    return result;
  }

  /// Whether a given feature is available. UI affordance only — the backend
  /// enforces the same answer independently (§11.2).
  bool allows(PremiumFeature feature) => switch (feature) {
    // Everything premium is gated on the one entitlement; the enum exists so
    // call sites read as intent rather than as a bare boolean.
    PremiumFeature.sync ||
    PremiumFeature.sharing ||
    PremiumFeature.customDisplayFormat ||
    PremiumFeature.widgetStyles ||
    PremiumFeature.liveActivity ||
    PremiumFeature.customReminderOffset ||
    PremiumFeature.calendarImport ||
    PremiumFeature.unlimitedTags => _current.isPremium,
  };

  void _emit(Entitlement entitlement) {
    _current = entitlement;
    if (!_controller.isClosed) _controller.add(entitlement);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
