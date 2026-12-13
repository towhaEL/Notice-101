import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required DateTime serverTime,
    required List<Notice> notices,

    /// Notices whose read save is in flight (double-tap guard).
    @Default(<String>{}) Set<String> savingIds,
    @Default(false) bool markingAll,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((n) => !n.isRead).length;
}

@riverpod
class NoticesController extends _$NoticesController {
  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    final feed = await ref.watch(noticeRepositoryProvider).getNotices();
    return NoticesState(serverTime: feed.serverTime, notices: feed.notices);
  }

  /// Pull to refresh. Errors land in `state`; the screen reacts to them.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object catch (_) {}
  }

  /// Optimistically marks [id] read. Returns false when the save failed and
  /// the notice was rolled back to unread.
  Future<bool> markRead(String id) async {
    final current = state.value;
    if (current == null || current.savingIds.contains(id)) return true;
    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead) return true;

    _update(
      (s) => s.copyWith(
        notices: _withRead(s.notices, {id}, isRead: true),
        savingIds: {...s.savingIds, id},
      ),
    );
    try {
      await _repository.markRead(id);
      _update((s) => s.copyWith(savingIds: s.savingIds.difference({id})));
      return true;
    } on Object catch (_) {
      _update(
        (s) => s.copyWith(
          notices: _withRead(s.notices, {id}, isRead: false),
          savingIds: s.savingIds.difference({id}),
        ),
      );
      return false;
    }
  }

  /// Optimistically marks every notice read. Returns false when the save
  /// failed and the previously unread notices were restored.
  Future<bool> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll) return true;
    final unreadIds = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    if (unreadIds.isEmpty) return true;

    _update(
      (s) => s.copyWith(
        notices: _withRead(s.notices, unreadIds, isRead: true),
        markingAll: true,
      ),
    );
    try {
      await _repository.markAllRead();
      _update((s) => s.copyWith(markingAll: false));
      return true;
    } on Object catch (_) {
      _update(
        (s) => s.copyWith(
          notices: _withRead(s.notices, unreadIds, isRead: false),
          markingAll: false,
        ),
      );
      return false;
    }
  }

  void _update(NoticesState Function(NoticesState) change) {
    // The screen may be gone by the time a save finishes.
    if (!ref.mounted) return;
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }

  static List<Notice> _withRead(
    List<Notice> notices,
    Set<String> ids, {
    required bool isRead,
  }) => [
    for (final n in notices)
      ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
  ];
}
