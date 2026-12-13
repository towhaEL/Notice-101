import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';

void main() {
  final notice = Notice(
    id: 'n_001',
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Moves to 5 PM.',
    bodyBn: '৫টায় হবে।',
    publishedAt: DateTime(2026, 12, 9, 9, 45),
    isRead: false,
  );

  test('bn picks Bangla', () {
    expect(notice.title('bn'), 'ক্লাসের সময় পরিবর্তন');
    expect(notice.body('bn'), '৫টায় হবে।');
  });

  test('en and unknown codes fall back to English', () {
    for (final code in ['en', 'fr']) {
      expect(notice.title(code), 'Class rescheduled');
      expect(notice.body(code), 'Moves to 5 PM.');
    }
  });
}
