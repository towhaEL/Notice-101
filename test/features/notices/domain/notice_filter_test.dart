import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';
import 'package:notice_101/features/notices/domain/enum/notice_filter.dart';

Notice notice(NoticeCategory category, {required bool isRead}) => Notice(
  id: '${category.name}_$isRead',
  category: category,
  titleEn: '',
  titleBn: '',
  bodyEn: '',
  bodyBn: '',
  publishedAt: DateTime(2026),
  isRead: isRead,
);

void main() {
  final notices = [
    for (final c in NoticeCategory.values)
      for (final read in [true, false]) notice(c, isRead: read),
  ];

  List<String> ids(NoticeFilter f) => [
    for (final n in notices.where(f.matches)) n.id,
  ];

  test('all matches everything', () {
    expect(ids(NoticeFilter.all), hasLength(notices.length));
  });

  test('unread matches only unread notices', () {
    expect(ids(NoticeFilter.unread), [
      'classes_false',
      'exams_false',
      'general_false',
    ]);
  });

  test('category filters match read and unread of that category', () {
    expect(ids(NoticeFilter.exams), ['exams_true', 'exams_false']);
    expect(ids(NoticeFilter.classes), ['classes_true', 'classes_false']);
    expect(ids(NoticeFilter.general), ['general_true', 'general_false']);
  });

  test('labelKey points at the filter translations', () {
    expect(NoticeFilter.unread.labelKey, 'filter.unread');
  });
}
