import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../domain/feedback_ticket.dart';

/// Submits tickets through the `submit-feedback` Edge Function
/// (technical-design.md §11.3).
///
/// The function validates, rate-limits and strips PII server-side. The client
/// constructing a clean payload is the first line, not the only one.
final class FeedbackRemoteService {
  const FeedbackRemoteService(this._client);

  final SupabaseClient _client;

  static const String _bucket = 'feedback-attachments';

  /// Feedback is available to every user including anonymous sessions, and is
  /// never paywalled.
  Future<Result<String>> submit(FeedbackTicket ticket) async {
    try {
      final response = await _client.functions.invoke(
        'submit-feedback',
        body: {
          'category': ticket.category.wireName,
          'message': ticket.message,
          if (ticket.email != null) 'email': ticket.email,
          if (ticket.attachmentPath != null)
            'attachment_path': ticket.attachmentPath,
          'diagnostics': ticket.diagnostics.toJson(),
        },
      );

      if (response.status == 429) {
        return Result.err(StateError('rate_limited'));
      }

      final data = response.data;
      if (data is Map && data['id'] is String) {
        return Result.ok(data['id'] as String);
      }
      return Result.err(
        StateError('submit-feedback returned ${response.status}'),
      );
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Screenshots are capped at 2MB and auto-deleted 180 days after ticket
  /// resolution (§11.4).
  Future<Result<String>> uploadAttachment(
    File file, {
    required String userId,
  }) async {
    try {
      final length = await file.length();
      if (length > maxAttachmentBytes) {
        return Result.err(StateError('attachment_too_large'));
      }

      final path =
          '$userId/${DateTime.now().toUtc().millisecondsSinceEpoch}.png';
      await _client.storage.from(_bucket).upload(path, file);
      return Result.ok('$_bucket/$path');
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  static const int maxAttachmentBytes = 2 * 1024 * 1024;
}
