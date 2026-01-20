// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProgress _$UserProgressFromJson(Map<String, dynamic> json) =>
    _UserProgress(
      xp: (json['xp'] as num).toInt(),
      level: (json['level'] as num).toInt(),
      consecutiveDays: (json['consecutiveDays'] as num).toInt(),
      totalWorkTime: (json['totalWorkTime'] as num).toInt(),
      lastWorkDate: DateTime.parse(json['lastWorkDate'] as String),
    );

Map<String, dynamic> _$UserProgressToJson(_UserProgress instance) =>
    <String, dynamic>{
      'xp': instance.xp,
      'level': instance.level,
      'consecutiveDays': instance.consecutiveDays,
      'totalWorkTime': instance.totalWorkTime,
      'lastWorkDate': instance.lastWorkDate.toIso8601String(),
    };
