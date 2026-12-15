import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/helper/relative_time.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';
import 'package:notice_101/features/notices/presentation/components/notice_skeleton.dart';
import 'package:notice_101/shared/theme/app_theme.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    this.saving = false,
    super.key,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;

  /// The read save is in flight: an opened card shows a body skeleton.
  final bool saving;

  static IconData iconFor(NoticeCategory category) => switch (category) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lang = context.locale.languageCode;
    final unread = !notice.isRead;
    final subtitle =
        '${relativeTime(notice.publishedAt, now: serverTime, locale: context.locale.toString())}'
        ' · ${'category.${notice.category.name}'.tr()}';

    // Unread is shown by weight, a "New" label and an accent border, not by
    // colour alone; read cards fade back.
    return Semantics(
      expanded: expanded,
      button: true,
      label: unread ? 'notices.unread_label'.tr() : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: unread || expanded ? 1 : 0.6,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            side: BorderSide(
              color: unread ? scheme.primary : scheme.outlineVariant,
              width: unread ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppSpacing.sm),
                        ),
                        child: Icon(
                          iconFor(notice.category),
                          size: 20,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title(lang),
                              style: text.titleSmall?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'notices.new'.tr(),
                          style: text.labelLarge?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: saving
                                ? const NoticeBodySkeleton()
                                : Text(
                                    notice.body(lang),
                                    style: text.bodyMedium,
                                  ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
