import 'package:notice_101/features/notices/data/models/notice_model.dart';
import 'package:notice_101/features/notices/data/models/notices_response_model.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';

extension NoticeModelMapper on NoticeModel {
  Notice toEntity() => Notice(
    id: id,
    // An unknown category from the API still shows, filed under General.
    category:
        NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
  );
}

extension NoticesResponseModelMapper on NoticesResponseModel {
  NoticeFeed toEntity() => NoticeFeed(
    serverTime: serverTime,
    notices: [for (final n in notices) n.toEntity()],
  );
}
