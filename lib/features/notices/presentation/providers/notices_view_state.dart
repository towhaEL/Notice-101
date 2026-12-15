import 'package:notice_101/features/notices/domain/enum/notice_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_view_state.g.dart';

typedef NoticesViewState = ({NoticeFilter filter, String? openedId});

/// Selected filter and opened notice. Kept in a provider (not widget state)
/// so they survive switching between the portrait and landscape views.
@Riverpod(keepAlive: true)
class NoticesView extends _$NoticesView {
  @override
  NoticesViewState build() => (filter: NoticeFilter.all, openedId: null);

  void select(NoticeFilter filter) => state = (filter: filter, openedId: null);

  void toggle(String id) => state = (
    filter: state.filter,
    openedId: state.openedId == id ? null : id,
  );

  void open(String id) => state = (filter: state.filter, openedId: id);

  /// Collapses [id] only if it is the opened notice.
  void close(String id) {
    if (state.openedId == id) state = (filter: state.filter, openedId: null);
  }
}
