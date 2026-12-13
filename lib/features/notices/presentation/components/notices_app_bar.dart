import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/fail_switch.dart';
import 'package:notice_101/features/notices/presentation/components/notice_actions.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

class NoticesAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const NoticesAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(noticesControllerProvider).value;
    return AppBar(
      title: Text('notices.title'.tr()),
      actions: [
        if (data != null)
          TextButton(
            onPressed: data.unreadCount == 0 || data.markingAll
                ? null
                : () => markAllNoticesRead(context),
            child: Text('notices.mark_all_read'.tr()),
          ),
        IconButton(
          tooltip: 'notices.switch_language'.tr(),
          icon: const Icon(Icons.translate),
          onPressed: () => context.setLocale(
            Locale(context.locale.languageCode == 'bn' ? 'en' : 'bn'),
          ),
        ),
        if (kDebugMode) const _DebugMenu(),
      ],
    );
  }
}

/// Debug builds only: force the next load or save to fail once.
class _DebugMenu extends ConsumerWidget {
  const _DebugMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failSwitch = ref.watch(failSwitchProvider);
    return PopupMenuButton<void>(
      tooltip: 'debug.menu'.tr(),
      icon: const Icon(Icons.bug_report_outlined),
      itemBuilder: (_) => [
        CheckedPopupMenuItem(
          checked: failSwitch.failNextLoad,
          onTap: () => failSwitch.failNextLoad = !failSwitch.failNextLoad,
          child: Text('debug.fail_next_load'.tr()),
        ),
        CheckedPopupMenuItem(
          checked: failSwitch.failNextSave,
          onTap: () => failSwitch.failNextSave = !failSwitch.failNextSave,
          child: Text('debug.fail_next_save'.tr()),
        ),
      ],
    );
  }
}
