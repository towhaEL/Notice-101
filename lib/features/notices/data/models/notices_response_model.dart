import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';

part 'notices_response_model.freezed.dart';
part 'notices_response_model.g.dart';

/// `GET /notices` → `{ server_time, notices: [...] }`.
@freezed
abstract class NoticesResponseModel with _$NoticesResponseModel {
  const factory NoticesResponseModel({
    required DateTime serverTime,
    required List<NoticeModel> notices,
  }) = _NoticesResponseModel;

  factory NoticesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseModelFromJson(json);
}
