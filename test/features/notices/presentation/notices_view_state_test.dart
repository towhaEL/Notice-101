import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';
import 'package:notice_101/features/notices/domain/enum/notice_filter.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_view_state.dart';
import 'package:notice_101/features/notices/presentation/providers/visible_notices.dart';

class MockNoticeRepository extends Mock implements NoticeRepository {}

Notice notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.exams,
  titleEn: '',
  titleBn: '',
  bodyEn: '',
  bodyBn: '',
  publishedAt: DateTime(2026, 12, 9),
  isRead: isRead,
);

void main() {
  late ProviderContainer container;
  late MockNoticeRepository repository;

  NoticesView view() => container.read(noticesViewProvider.notifier);
  List<String> visible() => [
    for (final n in container.read(visibleNoticesProvider)) n.id,
  ];

  setUp(() async {
    repository = MockNoticeRepository();
    when(() => repository.getNotices()).thenAnswer(
      (_) async => NoticeFeed(
        serverTime: DateTime(2026, 12, 9, 18),
        notices: [notice('a'), notice('b', isRead: true)],
      ),
    );
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(visibleNoticesProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  test('toggle opens a notice, and a second toggle collapses it', () {
    view().toggle('a');
    expect(container.read(noticesViewProvider).openedId, 'a');
    view().toggle('a');
    expect(container.read(noticesViewProvider).openedId, isNull);
  });

  test('close collapses only the notice it names', () {
    view().open('a');
    view().close('b');
    expect(container.read(noticesViewProvider).openedId, 'a');
    view().close('a');
    expect(container.read(noticesViewProvider).openedId, isNull);
  });

  test('select changes the filter and closes the opened notice', () {
    view().toggle('a');
    view().select(NoticeFilter.unread);

    expect(container.read(noticesViewProvider), (
      filter: NoticeFilter.unread,
      openedId: null,
    ));
    expect(visible(), ['a']);
  });

  test('the opened notice stays visible under Unread once read', () async {
    when(() => repository.markRead('a')).thenAnswer((_) async {});
    view().select(NoticeFilter.unread);
    view().toggle('a');

    await container.read(noticesControllerProvider.notifier).markRead('a');
    expect(visible(), ['a']);

    view().toggle('a');
    expect(visible(), isEmpty);
  });
}
