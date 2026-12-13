import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_view_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'visible_notices.g.dart';

/// Notices that match the filter. The opened notice stays visible even when
/// it no longer matches (e.g. it was just marked read under "Unread").
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final view = ref.watch(noticesViewProvider);
  final notices = ref.watch(noticesControllerProvider).value?.notices ?? [];
  return [
    for (final n in notices)
      if (n.id == view.openedId || view.filter.matches(n)) n,
  ];
}
