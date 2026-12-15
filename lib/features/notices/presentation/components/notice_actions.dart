import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_view_state.dart';

/// A failed save collapses the notice (it is unread again); Retry reopens it.
Future<void> markNoticeRead(BuildContext context, String id) => _save(
  context,
  (c) => c.markRead(id),
  'notices.mark_read_failed',
  saved: (s) =>
      !s.savingIds.contains(id) && s.notices.any((n) => n.id == id && n.isRead),
  onFailed: (container) =>
      container.read(noticesViewProvider.notifier).close(id),
  onRetry: (container) => container.read(noticesViewProvider.notifier).open(id),
);

Future<void> markAllNoticesRead(BuildContext context) => _save(
  context,
  (c) => c.markAllRead(),
  'notices.mark_all_failed',
  saved: (s) => !s.markingAll && s.unreadCount == 0,
);

/// Runs a save and offers Retry if it rolled back. Uses the provider
/// container and the root messenger, not the calling widget, so Retry still
/// works after the view was swapped by a rotation.
///
/// Snackbars with an action stay until dismissed, so the failure snackbar
/// closes itself once [saved] holds (e.g. Mark all read succeeded later).
Future<void> _save(
  BuildContext context,
  Future<bool> Function(NoticesController) save,
  String failedKey, {
  required bool Function(NoticesState) saved,
  void Function(ProviderContainer)? onFailed,
  void Function(ProviderContainer)? onRetry,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);

  Future<void> attempt() async {
    if (await save(container.read(noticesControllerProvider.notifier))) return;
    onFailed?.call(container);
    final bar = showNoticeSnackBar(
      messenger,
      failedKey.tr(),
      onRetry: () {
        onRetry?.call(container);
        attempt();
      },
    );
    late final ProviderSubscription<AsyncValue<NoticesState>> sub;
    sub = container.listen(noticesControllerProvider, (_, next) {
      final state = next.value;
      if (state == null || !saved(state)) return;
      sub.close();
      bar.close();
    });
    bar.closed.whenComplete(sub.close);
  }

  await attempt();
}

ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showNoticeSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  VoidCallback? onRetry,
}) {
  messenger.hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      action: onRetry == null
          ? null
          : SnackBarAction(
              label: 'notices.retry'.tr().toUpperCase(),
              onPressed: onRetry,
            ),
    ),
  );
}
