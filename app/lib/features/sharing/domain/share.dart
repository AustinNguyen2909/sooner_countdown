import 'package:freezed_annotation/freezed_annotation.dart';

part 'share.freezed.dart';
part 'share.g.dart';

/// A shared countdown, from the owner's point of view (technical-design.md §12).
@freezed
abstract class Share with _$Share {
  const Share._();

  const factory Share({
    required String id,
    required String eventId,
    required String ownerId,
    required String joinCode,
    required DateTime createdAt,
    DateTime? revokedAt,
    @Default(<ShareMember>[]) List<ShareMember> members,
  }) = _Share;

  factory Share.fromJson(Map<String, dynamic> json) => _$ShareFromJson(json);

  bool get isActive => revokedAt == null;

  /// The link handed to iMessage, WhatsApp or Stories. The web page behind it
  /// renders the countdown server-side, which makes every share a landing page
  /// (§12.2).
  String shareUrl(String baseUrl) => '$baseUrl/c/$joinCode';
}

/// Someone who joined a share. Members view and react; they never write to the
/// event (§12.3).
@freezed
abstract class ShareMember with _$ShareMember {
  const factory ShareMember({
    required String shareId,
    required String userId,
    String? displayName,

    /// A single emoji. Reactions are last-write-wins per member (§12.4).
    String? reaction,
    DateTime? joinedAt,
  }) = _ShareMember;

  factory ShareMember.fromJson(Map<String, dynamic> json) =>
      _$ShareMemberFromJson(json);
}

/// Why a join attempt failed, in terms the UI can explain.
enum JoinShareFailure {
  invalidCode,
  notFound,
  revoked,
  alreadyMember,

  /// `join-share` is rate-limited to 10 attempts per user per hour (§12.3).
  rateLimited,
  network,
}
