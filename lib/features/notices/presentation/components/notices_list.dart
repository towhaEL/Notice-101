import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/enum/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/components/notice_actions.dart';
import 'package:notice_101/features/notices/presentation/components/notice_card.dart';
import 'package:notice_101/features/notices/presentation/components/notice_filter_chips.dart';
import 'package:notice_101/features/notices/presentation/components/notice_skeleton.dart';
import 'package:notice_101/features/notices/presentation/components/status_view.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_view_state.dart';
import 'package:notice_101/features/notices/presentation/providers/visible_notices.dart';
import 'package:notice_101/shared/theme/app_theme.dart';

/// Loading / error / empty / list body shared by both orientations.
/// Landscape shows the filter chips in a side panel instead, so it passes
/// [showFilterChips] false.
class NoticesList extends ConsumerWidget {
  const NoticesList({this.showFilterChips = true, super.key});

  final bool showFilterChips;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(noticesControllerProvider, (_, next) {
      // A failed pull-to-refresh keeps the old list; just say so.
      if (next is AsyncError && next.hasValue) {
        showNoticeSnackBar(
          ScaffoldMessenger.of(context),
          'notices.refresh_failed'.tr(),
        );
      }
    });

    return switch (ref.watch(noticesControllerProvider)) {
      AsyncValue(value: final NoticesState data) => _list(context, ref, data),
      // Checked before error so Retry shows the skeleton again.
      AsyncValue(isLoading: true) => const NoticeSkeleton(),
      AsyncValue(error: != null) => Center(
        child: SingleChildScrollView(
          child: StatusView(
            icon: Icons.warning_amber_rounded,
            isError: true,
            title: 'state.error_title'.tr(),
            message: 'state.error_message'.tr(),
            actionLabel: 'notices.retry'.tr(),
            onAction: () => ref.invalidate(noticesControllerProvider),
          ),
        ),
      ),
      _ => const NoticeSkeleton(),
    };
  }

  Widget _list(BuildContext context, WidgetRef ref, NoticesState data) {
    final view = ref.watch(noticesViewProvider);
    final visible = ref.watch(visibleNoticesProvider);

    return RefreshIndicator(
      onRefresh: ref.read(noticesControllerProvider.notifier).refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Explicit padding drops ListView's automatic safe area, so add the
        // bottom inset back: the list scrolls behind the gesture bar but the
        // last card can rise above it.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (data.notices.isEmpty)
            const _EmptyView(
              Icons.campaign_outlined,
              'state.empty_title',
              'state.empty_message',
            )
          else ...[
            if (showFilterChips) ...[
              NoticeFilterChips(
                selected: view.filter,
                unreadCount: data.unreadCount,
                onSelected: ref.read(noticesViewProvider.notifier).select,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (visible.isEmpty)
              view.filter == NoticeFilter.unread
                  ? const _EmptyView(
                      Icons.done_all,
                      'state.caught_up_title',
                      'state.caught_up_message',
                    )
                  : const _EmptyView(
                      Icons.inbox_outlined,
                      'state.filtered_empty_title',
                      'state.filtered_empty_message',
                    ),
            for (final notice in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  serverTime: data.serverTime,
                  expanded: notice.id == view.openedId,
                  saving: data.savingIds.contains(notice.id),
                  onTap: () => _onTap(context, ref, notice),
                ),
              ),
          ],
        ],
      ),
    );
  }

  void _onTap(BuildContext context, WidgetRef ref, Notice notice) {
    ref.read(noticesViewProvider.notifier).toggle(notice.id);
    if (!notice.isRead) markNoticeRead(context, notice.id);
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView(this.icon, this.titleKey, this.messageKey);

  final IconData icon;
  final String titleKey;
  final String messageKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl * 3),
    child: StatusView(
      icon: icon,
      title: titleKey.tr(),
      message: messageKey.tr(),
    ),
  );
}
