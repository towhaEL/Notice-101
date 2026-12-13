import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';
import 'package:notice_101/features/notices/data/remapper/notice_model_mapper.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';

void main() {
  final json = {
    'id': 'n_001',
    'category': 'exams',
    'title_en': 'Exam reminder',
    'title_bn': 'পরীক্ষার অনুস্মারক',
    'body_en': 'Body',
    'body_bn': 'বডি',
    'published_at': '2026-12-09T16:00:01',
    'is_read': false,
  };

  test('maps snake_case JSON to the entity', () {
    final notice = NoticeModel.fromJson(json).toEntity();

    expect(notice.id, 'n_001');
    expect(notice.category, NoticeCategory.exams);
    expect(notice.titleBn, 'পরীক্ষার অনুস্মারক');
    expect(notice.publishedAt, DateTime(2026, 12, 9, 16, 0, 1));
    expect(notice.isRead, isFalse);
  });

  test('an unknown category becomes general', () {
    final notice = NoticeModel.fromJson({
      ...json,
      'category': 'sports',
    }).toEntity();

    expect(notice.category, NoticeCategory.general);
  });
}
