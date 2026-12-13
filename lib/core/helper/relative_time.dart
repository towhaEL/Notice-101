import 'package:easy_localization/easy_localization.dart';

/// "2 h ago", "Yesterday", "Mon", "28 Nov", measured against [now] (the
/// server clock) and with locale digits (Bangla shows ২, not 2).
String relativeTime(
  DateTime time, {
  required DateTime now,
  required String locale,
}) {
  final diff = now.difference(time);
  String n(int value) => NumberFormat.decimalPattern(locale).format(value);

  // A future timestamp (clock skew) also counts as "just now".
  if (diff.inMinutes < 1) return 'time.just_now'.tr();
  if (diff.inHours < 1) {
    return 'time.minutes_ago'.tr(args: [n(diff.inMinutes)]);
  }

  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(time.year, time.month, time.day)).inDays;
  if (days == 0) return 'time.hours_ago'.tr(args: [n(diff.inHours)]);
  if (days == 1) return 'time.yesterday'.tr();
  if (days < 7) return DateFormat.E(locale).format(time);
  return DateFormat.MMMd(locale).format(time);
}
