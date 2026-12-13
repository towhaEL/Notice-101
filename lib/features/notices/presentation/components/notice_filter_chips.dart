import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/features/notices/domain/enum/notice_filter.dart';
import 'package:notice_101/shared/theme/app_theme.dart';

class NoticeFilterChips extends StatelessWidget {
  const NoticeFilterChips({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
    super.key,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final filter in NoticeFilter.values)
          ChoiceChip(
            selected: filter == selected,
            onSelected: (_) => onSelected(filter),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(filter.labelKey.tr()),
                if (filter == NoticeFilter.unread && unreadCount > 0) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Badge(
                    label: Text(
                      NumberFormat.decimalPattern(
                        context.locale.toString(),
                      ).format(unreadCount),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
