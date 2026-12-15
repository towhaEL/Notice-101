import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/core/env/env.dart';
import 'package:notice_101/features/notices/domain/entity/notice.dart';
import 'package:notice_101/features/notices/domain/entity/notice_feed.dart';
import 'package:notice_101/features/notices/domain/enum/notice_category.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/components/notice_skeleton.dart';
import 'package:notice_101/features/notices/presentation/notices_landscape_view.dart';
import 'package:notice_101/features/notices/presentation/notices_portrait_view.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:notice_101/shared/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockNoticeRepository extends Mock implements NoticeRepository {}

Notice notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.exams,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body of $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: DateTime(2026, 12, 9, 16),
  isRead: isRead,
);

void main() {
  late MockNoticeRepository repository;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    repository = MockNoticeRepository();
    when(() => repository.getNotices()).thenAnswer(
      (_) async => NoticeFeed(
        serverTime: DateTime(2026, 12, 9, 18),
        notices: [notice('a'), notice('b', isRead: true)],
      ),
    );
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
          child: EasyLocalization(
            supportedLocales: Env.supportedLocales,
            path: 'assets/translations',
            fallbackLocale: const Locale('en'),
            startLocale: const Locale('en'),
            child: Builder(
              builder: (context) => MaterialApp(
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: const NoticesScreen(),
              ),
            ),
          ),
        ),
      );
      // Let easy_localization read the translation asset.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('tapping an unread notice expands it and marks it read', (
    tester,
  ) async {
    when(() => repository.markRead('a')).thenAnswer((_) async {});
    await pumpScreen(tester);

    expect(find.text('New'), findsOneWidget);
    expect(find.text('2 h ago · Exams'), findsNWidgets(2));
    expect(find.text('Body of a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Body of a'), findsOneWidget);
    expect(find.text('New'), findsNothing);
    verify(() => repository.markRead('a')).called(1);
  });

  testWidgets('failed save rolls back and offers Retry', (tester) async {
    when(
      () => repository.markRead('a'),
    ).thenAnswer((_) async => throw Exception('boom'));
    await pumpScreen(tester);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('New'), findsOneWidget);
    expect(find.text('Body of a'), findsNothing, reason: 'collapsed');
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);

    when(() => repository.markRead('a')).thenAnswer((_) async {});
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(find.text('Body of a'), findsOneWidget, reason: 'reopened');
    expect(find.text('New'), findsNothing);
  });

  testWidgets('the failure snackbar closes once Mark all read saves it', (
    tester,
  ) async {
    when(
      () => repository.markRead('a'),
    ).thenAnswer((_) async => throw Exception('boom'));
    when(() => repository.markAllRead()).thenAnswer((_) async => 1);
    await pumpScreen(tester);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't mark as read"), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsNothing);
    expect(find.text('New'), findsNothing);
  });

  testWidgets('an opened notice shows a body skeleton while saving', (
    tester,
  ) async {
    final save = Completer<void>();
    when(() => repository.markRead('a')).thenAnswer((_) => save.future);
    await pumpScreen(tester);

    await tester.tap(find.text('Title a'));
    // The shimmer repeats, so pump frames instead of settling.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(NoticeBodySkeleton), findsOneWidget);
    expect(find.text('Body of a'), findsNothing);

    save.complete();
    await tester.pumpAndSettle();

    expect(find.byType(NoticeBodySkeleton), findsNothing);
    expect(find.text('Body of a'), findsOneWidget);
  });

  testWidgets('unread filter shows the caught-up view', (tester) async {
    when(() => repository.markAllRead()).thenAnswer((_) async => 1);
    await pumpScreen(tester);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('landscape shows the filter panel and keeps state on rotate', (
    tester,
  ) async {
    when(() => repository.markRead('a')).thenAnswer((_) async {});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await pumpScreen(tester);

    expect(find.byType(NoticesPortraitView), findsOneWidget);
    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(874, 402);
    await tester.pumpAndSettle();

    expect(find.byType(NoticesLandscapeView), findsOneWidget);
    expect(find.text('Unread'), findsOneWidget);
    expect(find.text('Body of a'), findsOneWidget, reason: 'still opened');
  });

  testWidgets('load failure shows the error view with Retry', (tester) async {
    when(
      () => repository.getNotices(),
    ).thenAnswer((_) async => throw Exception('offline'));
    await pumpScreen(tester);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows the skeleton while loading', (tester) async {
    final load = Completer<NoticeFeed>();
    when(() => repository.getNotices()).thenAnswer((_) => load.future);
    await pumpScreen(tester);

    expect(find.byType(NoticeSkeleton), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
  });

  testWidgets('Retry on the error view reloads the notices', (tester) async {
    var calls = 0;
    when(() => repository.getNotices()).thenAnswer((_) async {
      if (calls++ == 0) throw Exception('offline');
      return NoticeFeed(
        serverTime: DateTime(2026, 12, 9, 18),
        notices: [notice('a')],
      );
    });
    await pumpScreen(tester);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('the list clears the bottom safe area', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);
    await pumpScreen(tester);

    expect(find.byType(NoticesPortraitView), findsOneWidget);
    final list = tester.widget<ListView>(find.byType(ListView));
    expect((list.padding! as EdgeInsets).bottom, AppSpacing.xl + 34);
  });

  testWidgets('no notices shows the empty view', (tester) async {
    when(() => repository.getNotices()).thenAnswer(
      (_) async =>
          NoticeFeed(serverTime: DateTime(2026, 12, 9, 18), notices: []),
    );
    await pumpScreen(tester);

    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('a failed refresh keeps the list and says so', (tester) async {
    await pumpScreen(tester);
    when(
      () => repository.getNotices(),
    ).thenAnswer((_) async => throw Exception('offline'));

    await tester.fling(find.text('Title a'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Title a'), findsOneWidget);
    expect(find.text("Couldn't refresh notices"), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);
  });
}
