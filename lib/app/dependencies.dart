import 'package:flutter_riverpod/misc.dart';
import 'package:notice_101/core/debug/fail_switch.dart';
import 'package:notice_101/core/env/app_environment.dart';
import 'package:notice_101/core/env/env.dart';
import 'package:notice_101/core/providers/core_providers.dart';
import 'package:notice_101/features/notices/data/data_source/mock/notice_mock_interceptor.dart';
import 'package:notice_101/features/notices/data/data_source/remote/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/repository_impl/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/repository/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: binds domain interfaces to data implementations, so
/// screens only ever import `domain/`.
List<Override> appOverrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  // There is no backend yet: development uses mock notices; production is
  // intentionally empty until a real API is available.
  if (Env.shared.name == AppEnvironment.development ||
      Env.shared.name == AppEnvironment.production)
    dioInterceptorsProvider.overrideWith(
      (ref) => [
        NoticeMockInterceptor(
          prefs: prefs,
          connectivity: ref.watch(connectivityProvider),
          failSwitch: ref.watch(failSwitchProvider),
          emptyData: Env.shared.name == AppEnvironment.production,
        ),
      ],
    ),
  noticeRepositoryProvider.overrideWith(
    (ref) =>
        NoticeRepositoryImpl(NoticeRemoteDataSource(ref.watch(dioProvider))),
  ),
];
