import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/shared/theme/app_theme.dart';

/// Placeholder rows shown while the first load is in flight.
class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget box(double width, double height) => _box(context, width, height);

    return Semantics(
      label: 'notices.loading'.tr(),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (_, _) => Row(
          children: [
            box(48, 48),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(double.infinity, 12),
                  const SizedBox(height: AppSpacing.sm),
                  box(120, 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Body placeholder for an opened notice while its read save is in flight.
class NoticeBodySkeleton extends StatelessWidget {
  const NoticeBodySkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'notices.loading'.tr(),
    child: _Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _box(context, double.infinity, 12),
          const SizedBox(height: AppSpacing.sm),
          _box(context, double.infinity, 12),
          const SizedBox(height: AppSpacing.sm),
          FractionallySizedBox(
            widthFactor: 0.6,
            child: _box(context, double.infinity, 12),
          ),
        ],
      ),
    ),
  );
}

Widget _box(BuildContext context, double width, double height) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    borderRadius: BorderRadius.circular(AppSpacing.sm),
  ),
);

/// Sweeps a highlight across [child]. Static when animations are disabled.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.child});

  final Widget child;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // The highlight moves from left of the bounds to right of them.
        final x = _controller.value * 4 - 2;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(x - 1, 0),
            end: Alignment(x + 1, 0),
            colors: [base, scheme.surface, base],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}
