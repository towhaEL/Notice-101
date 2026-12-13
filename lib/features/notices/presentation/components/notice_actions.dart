import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

Future<void> markNoticeRead(BuildContext context, String id) =>
    _save(context, (c) => c.markRead(id), 'notices.mark_read_failed');

Future<void> markAllNoticesRead(BuildContext context) =>
    _save(context, (c) => c.markAllRead(), 'notices.mark_all_failed');

/// Runs a save and offers Retry if it rolled back. Uses the provider
/// container and the root messenger, not the calling widget, so Retry still
/// works after the view was swapped by a rotation.
Future<void> _save(
  BuildContext context,
  Future<bool> Function(NoticesController) save,
  String failedKey,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);

  Future<void> attempt() async {
    if (await save(container.read(noticesControllerProvider.notifier))) return;
    showNoticeSnackBar(messenger, failedKey.tr(), onRetry: attempt);
  }

  await attempt();
}

void showNoticeSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  VoidCallback? onRetry,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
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
