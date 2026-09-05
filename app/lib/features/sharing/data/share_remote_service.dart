import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../domain/join_code.dart';
import '../domain/share.dart';

/// Stateless wrapper over the sharing Edge Functions and tables
/// (technical-design.md §11.3, §12).
///
/// Creating and joining go through Edge Functions rather than direct table
/// writes, because both need server-side work the client must not be trusted
/// with: entitlement verification, join-code generation, and rate limiting.
final class ShareRemoteService {
  const ShareRemoteService(this._client);

  final SupabaseClient _client;

  /// Generates a join code and returns the share. Verifies premium
  /// server-side — client-side gating is a UI affordance only (§11.2).
  Future<Result<Share>> createShare(String eventId) async {
    try {
      final response = await _client.functions.invoke(
        'create-share',
        body: {'event_id': eventId},
      );
      final data = response.data;
      if (data is! Map) {
        return Result.err(
          StateError('create-share returned ${response.status}'),
        );
      }
      return Result.ok(Share.fromJson(data.cast<String, dynamic>()));
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Validates the code and inserts the membership row.
  Future<Result<Share>> joinShare(JoinCode code) async {
    try {
      final response = await _client.functions.invoke(
        'join-share',
        body: {'join_code': code.raw},
      );

      if (response.status == 429) {
        return const Result.err(JoinShareFailure.rateLimited);
      }
      if (response.status == 404) {
        return const Result.err(JoinShareFailure.notFound);
      }
      if (response.status == 410) {
        return const Result.err(JoinShareFailure.revoked);
      }

      final data = response.data;
      if (data is! Map) {
        return const Result.err(JoinShareFailure.network);
      }
      return Result.ok(Share.fromJson(data.cast<String, dynamic>()));
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Revoking sets `revoked_at`. The next member pull returns 403 for that
  /// event, and the client removes it locally rather than leaving an orphan
  /// (§12.4).
  Future<Result<void>> revoke(String shareId) async {
    try {
      await _client
          .from('shares')
          .update({'revoked_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', shareId);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  Future<Result<List<ShareMember>>> membersOf(String shareId) async {
    try {
      final rows = await _client
          .from('share_members')
          .select()
          .eq('share_id', shareId);
      return Result.ok([for (final row in rows) ShareMember.fromJson(row)]);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// A member's reaction. Writes to `share_members`, never to the event, so
  /// there is no conflict to resolve on this path (§12.4).
  Future<Result<void>> react(
    String shareId,
    String userId,
    String? reaction,
  ) async {
    try {
      await _client
          .from('share_members')
          .update({'reaction': reaction})
          .eq('share_id', shareId)
          .eq('user_id', userId);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Realtime is used **only** for shared events, where a second user's change
  /// should appear within seconds (§6.5).
  ///
  /// Personal sync deliberately polls instead: holding a websocket open for a
  /// workload that changes a few times a day is dramatically more expensive for
  /// no user-visible gain.
  Stream<void> watchSharedEvents(List<String> shareIds) {
    if (shareIds.isEmpty) return const Stream.empty();

    final controller = StreamController<void>.broadcast();
    final channel = _client.channel('shared-events');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'events',
          callback: (_) => controller.add(null),
        )
        .subscribe();

    controller.onCancel = () async {
      await _client.removeChannel(channel);
      await controller.close();
    };

    return controller.stream;
  }
}
