import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/features/notices/data/data_source/remote/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';
import 'package:notice_101/features/notices/data/models/notices_response_model.dart';
import 'package:notice_101/features/notices/data/repository_impl/notice_repository_impl.dart';

class MockRemote extends Mock implements NoticeRemoteDataSource {}

NoticeModel model(String id, DateTime publishedAt) => NoticeModel(
  id: id,
  category: 'exams',
  titleEn: '',
  titleBn: '',
  bodyEn: '',
  bodyBn: '',
  publishedAt: publishedAt,
  isRead: false,
);

void main() {
  late MockRemote remote;
  late NoticeRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    repository = NoticeRepositoryImpl(remote);
  });

  test('maps the feed and sorts newest first', () async {
    final serverTime = DateTime(2026, 12, 9, 18);
    when(() => remote.getNotices(unreadOnly: true)).thenAnswer(
      (_) async => NoticesResponseModel(
        serverTime: serverTime,
        notices: [
          model('old', DateTime(2026, 12, 1)),
          model('new', DateTime(2026, 12, 9)),
          model('mid', DateTime(2026, 12, 5)),
        ],
      ),
    );

    final feed = await repository.getNotices(unreadOnly: true);

    expect(feed.serverTime, serverTime);
    expect(feed.notices.map((n) => n.id), ['new', 'mid', 'old']);
  });

  test('passes saves through and returns the read-all count', () async {
    when(() => remote.markRead('n_001')).thenAnswer((_) async {});
    when(() => remote.markAllRead()).thenAnswer((_) async => 3);

    await repository.markRead('n_001');

    verify(() => remote.markRead('n_001')).called(1);
    expect(await repository.markAllRead(), 3);
  });

  test('errors pass through', () async {
    // Dio fails asynchronously, so the stubs throw from a future too.
    when(
      () => remote.getNotices(),
    ).thenAnswer((_) => Future.error(Exception()));
    when(
      () => remote.markRead(any()),
    ).thenAnswer((_) => Future.error(Exception()));

    await expectLater(repository.getNotices(), throwsException);
    await expectLater(repository.markRead('n_001'), throwsException);
  });
}
