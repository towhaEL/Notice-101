import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/presentation/components/notice_filter_chips.dart';
import 'package:notice_101/features/notices/presentation/components/notices_app_bar.dart';
import 'package:notice_101/features/notices/presentation/components/notices_list.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_view_state.dart';
import 'package:notice_101/shared/theme/app_theme.dart';

class NoticesLandscapeView extends StatelessWidget {
  const NoticesLandscapeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NoticesAppBar(),
      body: SafeArea(
        top: false,
        child: Row(
          children: [
            const SizedBox(width: 240, child: _FilterPanel()),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const Expanded(child: NoticesList(showFilterChips: false)),
          ],
        ),
      ),
    );
  }
}

class _FilterPanel extends ConsumerWidget {
  const _FilterPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(noticesControllerProvider).value;
    // Nothing to filter while loading, on error, or with no notices at all.
    if (data == null || data.notices.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: NoticeFilterChips(
        selected: ref.watch(noticesViewProvider).filter,
        unreadCount: data.unreadCount,
        onSelected: ref.read(noticesViewProvider.notifier).select,
      ),
    );
  }
}
