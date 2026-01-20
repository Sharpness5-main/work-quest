// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkCategory _$WorkCategoryFromJson(Map<String, dynamic> json) =>
    _WorkCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$WorkCategoryToJson(_WorkCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
    };
