// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkRecord _$WorkRecordFromJson(Map<String, dynamic> json) => _WorkRecord(
  id: json['id'] as String,
  categoryId: json['categoryId'] as String,
  duration: (json['duration'] as num).toInt(),
  timestamp: DateTime.parse(json['timestamp'] as String),
  xpGained: (json['xpGained'] as num).toInt(),
  memo: json['memo'] as String?,
);

Map<String, dynamic> _$WorkRecordToJson(_WorkRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryId': instance.categoryId,
      'duration': instance.duration,
      'timestamp': instance.timestamp.toIso8601String(),
      'xpGained': instance.xpGained,
      'memo': instance.memo,
    };
