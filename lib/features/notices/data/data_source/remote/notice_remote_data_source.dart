import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/models/notices_response_model.dart';

/// The notices API over Dio. In development the mock interceptor answers
/// every call, so nothing reaches the network.
class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseModel> getNotices({bool unreadOnly = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {if (unreadOnly) 'filter': 'unread'},
    );
    return NoticesResponseModel.fromJson(res.data!);
  }

  Future<void> markRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<int> markAllRead() async {
    final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return res.data!['updated'] as int;
  }
}
