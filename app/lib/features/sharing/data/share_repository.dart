import 'dart:async';

import '../../../core/env/env.dart';
import '../../../core/result/result.dart';
import '../../events/data/event_repository.dart';
import '../domain/join_code.dart';
import '../domain/share.dart';
import 'share_remote_service.dart';

/// Owns sharing state and the three convergence paths a member's device uses
/// (technical-design.md §12.4).
///
/// Realtime is fastest but only reaches a foregrounded app; silent push is
/// best-effort; the foreground pull on resume is the correctness guarantee.
/// This class subscribes to the first and delegates the third to the sync
/// engine — it never treats either of the fast paths as reliable.
final class ShareRepository {
  ShareRepository({
    required ShareRemoteService remote,
    required EventRepository events,
  }) : _remote = remote,
       _events = events;

  final ShareRemoteService _remote;
  final EventRepository _events;

  final Map<String, Share> _shares = {};
  StreamSubscription<void>? _realtime;

  final _controller = StreamController<List<Share>>.broadcast();
  Stream<List<Share>> get shares => _controller.stream;
  List<Share> get current => _shares.values.toList(growable: false);

  /// Shares an event and returns the link to hand to the share sheet.
  Future<Result<String>> share(String eventId) async {
    final result = await _remote.createShare(eventId);

    switch (result) {
      case Err<Share>(:final error, :final stackTrace):
        return Result.err(error, stackTrace);

      case Ok<Share>(:final value):
        _shares[value.id] = value;
        _emit();

        // The event now carries a share_id, which the widget payload flags so
        // native code can render an ownership marker (§9.7).
        final event = await _events.watchById(eventId).first;
        if (event != null) {
          await _events.save(
            event.copyWith(shareId: value.id),
            syncEnabled: true,
          );
        }

        return Result.ok(value.shareUrl(Env.shareBaseUrl));
    }
  }

  /// Joins by code. Validation happens locally first so an obviously malformed
  /// code does not spend one of the ten hourly attempts (§12.3).
  Future<Result<Share>> join(String rawCode) async {
    final code = JoinCode.tryParse(rawCode);
    if (code == null) return const Result.err(JoinShareFailure.invalidCode);

    final result = await _remote.joinShare(code);
    if (result case Ok<Share>(:final value)) {
      _shares[value.id] = value;
      _emit();
      _resubscribe();
    }
    return result;
  }

  Future<Result<void>> revoke(String shareId) async {
    final result = await _remote.revoke(shareId);
    if (result.isOk) {
      _shares.remove(shareId);
      _emit();
      _resubscribe();
    }
    return result;
  }

  Future<Result<void>> react(String shareId, String userId, String? reaction) =>
      _remote.react(shareId, userId, reaction);

  /// Starts the Realtime subscription. [onChanged] should trigger a delta pull
  /// rather than trusting the notification's contents.
  void listen(Future<void> Function() onChanged) {
    _onChanged = onChanged;
    _resubscribe();
  }

  Future<void> Function()? _onChanged;

  void _resubscribe() {
    _realtime?.cancel();
    final onChanged = _onChanged;
    if (onChanged == null || _shares.isEmpty) return;

    _realtime = _remote
        .watchSharedEvents(_shares.keys.toList())
        .listen((_) => onChanged());
  }

  void _emit() {
    if (!_controller.isClosed) _controller.add(current);
  }

  Future<void> dispose() async {
    await _realtime?.cancel();
    await _controller.close();
  }
}
