import 'package:freezed_annotation/freezed_annotation.dart';
import 'badge_enums.dart';

part 'badge.freezed.dart';
part 'badge.g.dart';

@freezed
abstract class Badge with _$Badge {
  const factory Badge({
    required String id,
    required BadgeType type,
    required BadgeRank rank,
    required DateTime acquiredDate,
    required int acquiredCount,
  }) = _Badge;

  factory Badge.fromJson(Map<String, dynamic> json) => _$BadgeFromJson(json);
}
