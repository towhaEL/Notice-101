import 'package:notice_101/features/notices/data/data_source/remote/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/remapper/notice_model_mapper.dart';
import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote);

  final NoticeRemoteDataSource _remote;

  @override
  Future<NoticeFeed> getNotices({bool unreadOnly = false}) async {
    final feed = (await _remote.getNotices(unreadOnly: unreadOnly)).toEntity();
    return feed.copyWith(
      notices: [...feed.notices]
        ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
    );
  }

  @override
  Future<void> markRead(String id) => _remote.markRead(id);

  @override
  Future<int> markAllRead() => _remote.markAllRead();
}
