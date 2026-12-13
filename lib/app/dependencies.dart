import 'package:flutter_riverpod/misc.dart';
import 'package:notice_101/core/providers/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: binds domain interfaces to data implementations, so
/// screens only ever import `domain/`.
List<Override> appOverrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
];
