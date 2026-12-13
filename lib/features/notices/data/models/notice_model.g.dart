// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeModel _$NoticeModelFromJson(Map<String, dynamic> json) => _NoticeModel(
  id: json['id'] as String,
  category: json['category'] as String,
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: DateTime.parse(json['published_at'] as String),
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$NoticeModelToJson(_NoticeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt.toIso8601String(),
      'is_read': instance.isRead,
    };
