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
  // No real backend: development answers every call from the mock API.
  if (Env.shared.name == AppEnvironment.development)
    dioInterceptorsProvider.overrideWith(
      (ref) => [
        NoticeMockInterceptor(
          prefs: prefs,
          connectivity: ref.watch(connectivityProvider),
          failSwitch: ref.watch(failSwitchProvider),
        ),
      ],
    ),
  noticeRepositoryProvider.overrideWith(
    (ref) =>
        NoticeRepositoryImpl(NoticeRemoteDataSource(ref.watch(dioProvider))),
  ),
];
