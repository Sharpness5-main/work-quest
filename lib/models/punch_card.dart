import 'package:freezed_annotation/freezed_annotation.dart';
import 'badge_enums.dart';

part 'punch_card.freezed.dart';
part 'punch_card.g.dart';

@freezed
abstract class PunchCardSlot with _$PunchCardSlot {
  const factory PunchCardSlot({
    required String badgeId,
    required BadgeType badgeType,
    required BadgeRank rank,
    required DateTime acquiredDate,
  }) = _PunchCardSlot;

  factory PunchCardSlot.fromJson(Map<String, dynamic> json) =>
      _$PunchCardSlotFromJson(json);
}

@freezed
abstract class PunchCard with _$PunchCard {
  const factory PunchCard({
    required DateTime weekStartDate,
    required List<PunchCardSlot> slots,
    required int filledCount,
  }) = _PunchCard;

  factory PunchCard.fromJson(Map<String, dynamic> json) =>
      _$PunchCardFromJson(json);
}
