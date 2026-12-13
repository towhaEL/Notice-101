import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  /// Translation key for the chip label.
  String get labelKey => 'filter.$name';

  bool matches(Notice n) => switch (this) {
    all => true,
    unread => !n.isRead,
    exams => n.category == NoticeCategory.exams,
    classes => n.category == NoticeCategory.classes,
    general => n.category == NoticeCategory.general,
  };
}
