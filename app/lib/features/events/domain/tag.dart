import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag.freezed.dart';
part 'tag.g.dart';

/// A user-defined label. The free tier is limited to three, enforced both
/// client-side and by a Postgres check on insert (technical-design.md §4.2).
@freezed
abstract class Tag with _$Tag {
  const factory Tag({
    required String id,
    required String name,
    @Default(0xFF8E8E93) int colour,
    String? ownerId,
    DateTime? deletedAt,
  }) = _Tag;

  factory Tag.fromJson(Map<String, dynamic> json) => _$TagFromJson(json);

  /// Free-tier ceiling (§4.2).
  static const int freeTierLimit = 3;
}
