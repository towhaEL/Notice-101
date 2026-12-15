import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/core/debug/fail_switch.dart';
import 'package:notice_101/features/notices/data/data_source/mock/notice_mock_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockConnectivity connectivity;
  late FailSwitch failSwitch;

  /// A fresh interceptor over the same prefs is an app restart.
  Future<Dio> createApi({bool emptyData = false}) async =>
      Dio(BaseOptions(baseUrl: 'https://mock.test'))
        ..interceptors.add(
          NoticeMockInterceptor(
            prefs: await SharedPreferences.getInstance(),
            connectivity: connectivity,
            failSwitch: failSwitch,
            emptyData: emptyData,
            loadDelay: Duration.zero,
            saveDelay: Duration.zero,
          ),
        );

  Future<List<Map<String, dynamic>>> notices(Dio api, {String? filter}) async {
    final res = await api.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': ?filter},
    );
    return (res.data!['notices'] as List).cast<Map<String, dynamic>>();
  }

  Matcher dioError({int? status, DioExceptionType? type}) => isA<DioException>()
      .having((e) => e.response?.statusCode, 'status', status)
      .having((e) => e.type, 'type', type ?? DioExceptionType.badResponse);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    connectivity = MockConnectivity();
    failSwitch = FailSwitch();
    when(
      () => connectivity.checkConnectivity(),
    ).thenAnswer((_) async => [ConnectivityResult.wifi]);
  });

  test('GET /notices returns server_time and 12 notices', () async {
    final res = await (await createApi()).get<Map<String, dynamic>>('/notices');

    expect(res.statusCode, 200);
    expect(res.data!['server_time'], isA<String>());
    expect(res.data!['notices'], hasLength(12));
  });

  test('empty data returns no notices without checking connectivity', () async {
    when(
      () => connectivity.checkConnectivity(),
    ).thenAnswer((_) async => [ConnectivityResult.none]);

    final api = await createApi(emptyData: true);
    final res = await api.get<Map<String, dynamic>>('/notices');

    expect(res.statusCode, 200);
    expect(res.data!['server_time'], isA<String>());
    expect(res.data!['notices'], isEmpty);
    verifyNever(() => connectivity.checkConnectivity());
  });

  test('?filter=unread returns only unread notices', () async {
    final unread = await notices(await createApi(), filter: 'unread');

    expect(unread, isNotEmpty);
    expect(unread.every((n) => n['is_read'] == false), isTrue);
  });

  test('a read shows on the next GET and survives a restart', () async {
    final api = await createApi();
    final res = await api.post<Map<String, dynamic>>('/notices/n_001/read');

    expect(res.data, {'id': 'n_001', 'is_read': true});
    for (final dio in [api, await createApi()]) {
      final n = (await notices(dio)).firstWhere((n) => n['id'] == 'n_001');
      expect(n['is_read'], isTrue);
    }
  });

  test('read-all returns the count, then 0', () async {
    final api = await createApi();
    final unread = (await notices(api, filter: 'unread')).length;

    final first = await api.post<Map<String, dynamic>>('/notices/read-all');
    final second = await api.post<Map<String, dynamic>>('/notices/read-all');

    expect(first.data, {'updated': unread});
    expect(second.data, {'updated': 0});
    expect(await notices(await createApi(), filter: 'unread'), isEmpty);
  });

  test('unknown notice id and unknown route return 404', () async {
    final api = await createApi();

    await expectLater(
      api.post<void>('/notices/nope/read'),
      throwsA(dioError(status: 404)),
    );
    await expectLater(api.get<void>('/other'), throwsA(dioError(status: 404)));
  });

  test('offline fails with a connection error', () async {
    when(
      () => connectivity.checkConnectivity(),
    ).thenAnswer((_) async => [ConnectivityResult.none]);

    await expectLater(
      (await createApi()).get<void>('/notices'),
      throwsA(dioError(type: DioExceptionType.connectionError)),
    );
  });

  test('fail switch fails the next load once', () async {
    final api = await createApi();
    failSwitch.failNextLoad = true;

    await expectLater(notices(api), throwsA(dioError(status: 500)));
    expect(await notices(api), hasLength(12));
  });

  test('fail switch fails the next save once, with no side effect', () async {
    final api = await createApi();
    failSwitch.failNextSave = true;

    await expectLater(
      api.post<void>('/notices/n_001/read'),
      throwsA(dioError(status: 500)),
    );
    final n = (await notices(api)).firstWhere((n) => n['id'] == 'n_001');
    expect(n['is_read'], isFalse);
    await api.post<void>('/notices/n_001/read');
  });
}
