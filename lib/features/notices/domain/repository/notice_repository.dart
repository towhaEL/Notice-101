import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository.g.dart';

/// Any thrown error means the call failed; the UI shows a fixed message.
abstract interface class NoticeRepository {
  /// Notices newest first, with the server's clock.
  Future<NoticeFeed> getNotices({bool unreadOnly = false});

  Future<void> markRead(String id);

  /// Returns how many notices changed.
  Future<int> markAllRead();
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('Bound in app/dependencies.dart');
