// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'punch_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PunchCardSlot _$PunchCardSlotFromJson(Map<String, dynamic> json) =>
    _PunchCardSlot(
      badgeId: json['badgeId'] as String,
      badgeType: $enumDecode(_$BadgeTypeEnumMap, json['badgeType']),
      rank: $enumDecode(_$BadgeRankEnumMap, json['rank']),
      acquiredDate: DateTime.parse(json['acquiredDate'] as String),
    );

Map<String, dynamic> _$PunchCardSlotToJson(_PunchCardSlot instance) =>
    <String, dynamic>{
      'badgeId': instance.badgeId,
      'badgeType': instance.badgeType,
      'rank': instance.rank,
      'acquiredDate': instance.acquiredDate.toIso8601String(),
    };

const _$BadgeTypeEnumMap = {
  BadgeType.dailyWorker: 'dailyWorker',
  BadgeType.longTime: 'longTime',
  BadgeType.streak: 'streak',
  BadgeType.multiTask: 'multiTask',
  BadgeType.marathon: 'marathon',
  BadgeType.nighter: 'nighter',
  BadgeType.mornings: 'mornings',
  BadgeType.milestone: 'milestone',
};

const _$BadgeRankEnumMap = {
  BadgeRank.bronze: 'bronze',
  BadgeRank.silver: 'silver',
  BadgeRank.gold: 'gold',
  BadgeRank.platinum: 'platinum',
};

_PunchCard _$PunchCardFromJson(Map<String, dynamic> json) => _PunchCard(
  weekStartDate: DateTime.parse(json['weekStartDate'] as String),
  slots: (json['slots'] as List<dynamic>)
      .map((e) => PunchCardSlot.fromJson(e as Map<String, dynamic>))
      .toList(),
  filledCount: (json['filledCount'] as num).toInt(),
);

Map<String, dynamic> _$PunchCardToJson(_PunchCard instance) =>
    <String, dynamic>{
      'weekStartDate': instance.weekStartDate.toIso8601String(),
      'slots': instance.slots,
      'filledCount': instance.filledCount,
    };
