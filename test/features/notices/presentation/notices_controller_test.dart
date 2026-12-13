import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

class MockNoticeRepository extends Mock implements NoticeRepository {}

Notice notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body',
  bodyBn: 'বিবরণ',
  publishedAt: DateTime(2026, 12, 9),
  isRead: isRead,
);

void main() {
  late MockNoticeRepository repository;
  late ProviderContainer container;

  NoticesState read() => container.read(noticesControllerProvider).value!;
  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) => read().notices.firstWhere((n) => n.id == id).isRead;

  setUp(() async {
    repository = MockNoticeRepository();
    when(() => repository.getNotices()).thenAnswer(
      (_) async => NoticeFeed(
        serverTime: DateTime(2026, 12, 9, 18),
        notices: [notice('a'), notice('b'), notice('c', isRead: true)],
      ),
    );
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Keep the auto-dispose provider alive for the whole test.
    container.listen(noticesControllerProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  test('loads notices and counts unread', () {
    expect(read().notices, hasLength(3));
    expect(read().unreadCount, 2);
  });

  test('refresh completes only after the new load finishes', () async {
    final reload = Completer<NoticeFeed>();
    when(() => repository.getNotices()).thenAnswer((_) => reload.future);

    var done = false;
    final refresh = controller().refresh().then((_) => done = true);
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);

    reload.complete(
      NoticeFeed(serverTime: DateTime(2026, 12, 9, 19), notices: <Notice>[]),
    );
    await refresh;
    expect(read().notices, isEmpty);
    verify(() => repository.getNotices()).called(2);
  });

  test('markRead is optimistic and keeps the change on success', () async {
    final save = Completer<void>();
    when(() => repository.markRead('a')).thenAnswer((_) => save.future);

    final result = controller().markRead('a');
    expect(isRead('a'), isTrue, reason: 'marked read before the save ends');
    expect(read().unreadCount, 1);

    save.complete();
    expect(await result, isTrue);
    expect(isRead('a'), isTrue);
    expect(read().savingIds, isEmpty);
  });

  test('markRead rolls back when the save fails', () async {
    when(() => repository.markRead('a')).thenThrow(Exception('boom'));

    expect(await controller().markRead('a'), isFalse);
    expect(isRead('a'), isFalse);
    expect(read().unreadCount, 2);
    expect(read().savingIds, isEmpty);
  });

  test('double tap sends one save', () async {
    final save = Completer<void>();
    when(() => repository.markRead('a')).thenAnswer((_) => save.future);

    final first = controller().markRead('a');
    final second = controller().markRead('a');
    save.complete();
    await Future.wait([first, second]);

    verify(() => repository.markRead('a')).called(1);
  });

  test('markAllRead rolls back only the previously unread notices', () async {
    when(
      () => repository.markAllRead(),
    ).thenAnswer((_) async => throw Exception('boom'));

    final result = controller().markAllRead();
    expect(read().unreadCount, 0);
    expect(read().markingAll, isTrue);

    expect(await result, isFalse);
    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    expect(isRead('c'), isTrue);
    expect(read().markingAll, isFalse);
  });

  test('markAllRead ignores a second tap while saving', () async {
    final save = Completer<int>();
    when(() => repository.markAllRead()).thenAnswer((_) => save.future);

    final first = controller().markAllRead();
    await controller().markAllRead();
    save.complete(2);
    expect(await first, isTrue);

    verify(() => repository.markAllRead()).called(1);
  });
}
