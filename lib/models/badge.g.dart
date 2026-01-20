// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Badge _$BadgeFromJson(Map<String, dynamic> json) => _Badge(
  id: json['id'] as String,
  type: $enumDecode(_$BadgeTypeEnumMap, json['type']),
  rank: $enumDecode(_$BadgeRankEnumMap, json['rank']),
  acquiredDate: DateTime.parse(json['acquiredDate'] as String),
  acquiredCount: (json['acquiredCount'] as num).toInt(),
);

Map<String, dynamic> _$BadgeToJson(_Badge instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'rank': instance.rank,
  'acquiredDate': instance.acquiredDate.toIso8601String(),
  'acquiredCount': instance.acquiredCount,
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
