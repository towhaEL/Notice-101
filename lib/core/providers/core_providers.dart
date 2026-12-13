import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:notice_101/core/env/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'core_providers.g.dart';

/// Loaded asynchronously before `runApp`, then injected via an override in
/// `Env.bootstrap`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('Overridden in Env.bootstrap');

@Riverpod(keepAlive: true)
Connectivity connectivity(Ref ref) => Connectivity();

/// Extra Dio interceptors, bound in `app/dependencies.dart` (e.g. the mock
/// API in development), so core never imports a feature.
@Riverpod(keepAlive: true)
List<Interceptor> dioInterceptors(Ref ref) => const [];

@Riverpod(keepAlive: true)
Dio dio(Ref ref) => Dio(
  BaseOptions(
    baseUrl: Env.shared.baseUrl,
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 12),
    contentType: 'application/json',
  ),
)..interceptors.addAll(ref.watch(dioInterceptorsProvider));
