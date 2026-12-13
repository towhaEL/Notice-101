import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/dependencies.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class Env {
  Env() {
    shared = this;
    bootstrap(() => const App());
  }

  static late Env shared;
  abstract String name;
  abstract String baseUrl;

  static const supportedLocales = [Locale('en'), Locale('bn')];

  Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      log(details.exceptionAsString(), stackTrace: details.stack);
    };
    await EasyLocalization.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();

    runApp(
      ProviderScope(
        // No silent auto-retry: a failed load shows the error view and its
        // Retry button right away.
        retry: (_, _) => null,
        overrides: appOverrides(prefs),
        child: EasyLocalization(
          supportedLocales: supportedLocales,
          path: 'assets/translations',
          fallbackLocale: supportedLocales.first,
          child: await builder(),
        ),
      ),
    );
  }
}
