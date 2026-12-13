import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_101/core/helper/relative_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Matches the fixed `server_time` in assets/mock/notices.json.
final now = DateTime(2026, 12, 9, 18);

/// Pumps EasyLocalization with the real translation files in [locale], then
/// returns `relativeTime` for each of [times].
Future<List<String>> format(
  WidgetTester tester,
  String locale,
  List<DateTime> times,
) async {
  // Translation assets load with real I/O, which fake async never finishes.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        startLocale: Locale(locale),
        path: 'assets/translations',
        // Translations are loaded by the localization delegate, as in the app.
        child: Builder(
          builder: (context) => MaterialApp(
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const SizedBox(),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pump();
  // `.tr()` reads the global Localization instance loaded above.
  return [for (final t in times) relativeTime(t, now: now, locale: locale)];
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
  });

  final times = [
    now.add(const Duration(minutes: 5)), // future: clock skew
    now.subtract(const Duration(seconds: 30)),
    now.subtract(const Duration(minutes: 5)),
    now.subtract(const Duration(hours: 2)),
    DateTime(2026, 12, 8, 23, 59), // 18 h ago but yesterday
    DateTime(2026, 12, 7, 11, 59), // Monday
    DateTime(2026, 11, 28, 9),
  ];

  testWidgets('English', (tester) async {
    expect(await format(tester, 'en', times), [
      'Just now',
      'Just now',
      '5 min ago',
      '2 h ago',
      'Yesterday',
      'Mon',
      'Nov 28',
    ]);
  });

  testWidgets('Bangla uses Bangla words and digits', (tester) async {
    final out = await format(tester, 'bn', times);
    expect(out.sublist(0, 5), [
      'এইমাত্র',
      'এইমাত্র',
      '৫ মিনিট আগে',
      '২ ঘণ্টা আগে',
      'গতকাল',
    ]);
    expect(out[5], DateFormat.E('bn').format(times[5]));
    expect(out[6], contains('২৮'));
  });
}
