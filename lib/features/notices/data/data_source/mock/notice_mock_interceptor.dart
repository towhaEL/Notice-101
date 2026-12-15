import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/core/debug/fail_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fake notices API backed by `assets/mock/notices.json`, or an empty response
/// when [emptyData] is enabled.
///
/// Answers every request itself and never calls `handler.next`, so no request
/// reaches the network. Read flags live in memory (the next GET reflects a
/// save) and in shared_preferences (they survive an app restart).
class NoticeMockInterceptor extends Interceptor {
  NoticeMockInterceptor({
    required SharedPreferences prefs,
    required Connectivity connectivity,
    required FailSwitch failSwitch,
    this.emptyData = false,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
    Future<String> Function()? loadJson,
  }) : _prefs = prefs,
       _connectivity = connectivity,
       _failSwitch = failSwitch,
       _loadJson =
           loadJson ??
           (() => rootBundle.loadString('assets/mock/notices.json'));

  static const readIdsKey = 'notice_read_ids';
  static final _readPath = RegExp(r'^/notices/([^/]+)/read$');

  final SharedPreferences _prefs;
  final Connectivity _connectivity;
  final FailSwitch _failSwitch;
  final Future<String> Function() _loadJson;
  final bool emptyData;
  final Duration loadDelay;
  final Duration saveDelay;

  String? _serverTime;
  List<Map<String, dynamic>>? _notices;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isGet = options.method == 'GET';
    if (!emptyData) {
      // Wait first, so the skeleton shows before an error too.
      await Future<void>.delayed(isGet ? loadDelay : saveDelay);

      final results = await _connectivity.checkConnectivity();
      if (results.every((r) => r == ConnectivityResult.none)) {
        return handler.reject(
          DioException.connectionError(
            requestOptions: options,
            reason: 'No internet connection',
          ),
        );
      }
      if (isGet ? _failSwitch.takeLoad() : _failSwitch.takeSave()) {
        return handler.reject(_error(options, 500));
      }
    }

    await _loadDb();
    final response = isGet ? _get(options) : await _post(options);
    if (response == null) return handler.reject(_error(options, 404));
    handler.resolve(response);
  }

  Response<Object>? _get(RequestOptions options) {
    if (options.path != '/notices') return null;
    final unreadOnly = options.queryParameters['filter'] == 'unread';
    final notices = [
      // Comment out the next line to see the empty state.
      ..._notices!,
    ];
    return _ok(options, {
      'server_time': _serverTime,
      'notices': [
        for (final n in notices)
          if (!unreadOnly || n['is_read'] != true) n,
      ],
    });
  }

  Future<Response<Object>?> _post(RequestOptions options) async {
    if (options.path == '/notices/read-all') {
      final updated = _notices!.where((n) => n['is_read'] != true).length;
      await _setRead((_) => true);
      return _ok(options, {'updated': updated});
    }
    final id = _readPath.firstMatch(options.path)?.group(1);
    if (id == null || !_notices!.any((n) => n['id'] == id)) return null;
    await _setRead((n) => n['id'] == id);
    return _ok(options, {'id': id, 'is_read': true});
  }

  Future<void> _loadDb() async {
    if (_notices != null) return;
    if (emptyData) {
      _serverTime = DateTime.now().toUtc().toIso8601String();
      _notices = [];
      return;
    }
    final json = jsonDecode(await _loadJson()) as Map<String, dynamic>;
    final readIds = (_prefs.getStringList(readIdsKey) ?? const []).toSet();
    _serverTime = json['server_time'] as String;
    _notices = [
      for (final n in (json['notices'] as List).cast<Map<String, dynamic>>())
        readIds.contains(n['id']) ? {...n, 'is_read': true} : n,
    ];
  }

  /// Marks matching notices read in memory, then persists every read id.
  Future<void> _setRead(bool Function(Map<String, dynamic>) where) async {
    _notices = [
      for (final n in _notices!) where(n) ? {...n, 'is_read': true} : n,
    ];
    await _prefs.setStringList(readIdsKey, [
      for (final n in _notices!)
        if (n['is_read'] == true) n['id'] as String,
    ]);
  }

  static Response<Object> _ok(RequestOptions options, Object data) =>
      Response(requestOptions: options, statusCode: 200, data: data);

  static DioException _error(RequestOptions options, int status) =>
      DioException.badResponse(
        statusCode: status,
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: status),
      );
}
