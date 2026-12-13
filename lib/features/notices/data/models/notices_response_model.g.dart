// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticesResponseModel _$NoticesResponseModelFromJson(
  Map<String, dynamic> json,
) => _NoticesResponseModel(
  serverTime: DateTime.parse(json['server_time'] as String),
  notices: (json['notices'] as List<dynamic>)
      .map((e) => NoticeModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NoticesResponseModelToJson(
  _NoticesResponseModel instance,
) => <String, dynamic>{
  'server_time': instance.serverTime.toIso8601String(),
  'notices': instance.notices.map((e) => e.toJson()).toList(),
};
