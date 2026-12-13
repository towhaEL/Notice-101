import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';

part 'notice.freezed.dart';

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
  }) = _Notice;

  const Notice._();

  /// Bangla for `bn`, English for anything else.
  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;

  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
