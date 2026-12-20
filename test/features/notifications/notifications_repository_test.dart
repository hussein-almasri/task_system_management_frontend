import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/features/notifications/data/notifications_repository.dart';

void main() {
  test('parses list data and unread count from the Laravel wrapper', () async {
    final api = _FakeApiRequester(
      getData: {
        'data': [_notificationJson(7, taskId: null, isRead: false)],
        'meta': {'unread_count': 3},
      },
    );
    final repository = LaravelNotificationsRepository(api);

    final feed = await repository.getNotifications();

    expect(api.lastGetPath, 'notifications');
    expect(feed.notifications, hasLength(1));
    expect(feed.notifications.single.taskId, isNull);
    expect(feed.unreadCount, 3);
  });

  test('marks one notification read without sending a request body', () async {
    final api = _FakeApiRequester(
      patchData: {'data': _notificationJson(7, taskId: 19, isRead: true)},
    );
    final repository = LaravelNotificationsRepository(api);

    final notification = await repository.markAsRead(7);

    expect(api.lastPatchPath, 'notifications/7/read');
    expect(api.lastPatchData, isNull);
    expect(notification.id, 7);
    expect(notification.isRead, isTrue);
  });

  test('marks all as read without a body and parses updated_count', () async {
    final api = _FakeApiRequester(
      patchData: {
        'message': 'Notifications marked as read.',
        'updated_count': 5,
      },
    );
    final repository = LaravelNotificationsRepository(api);

    final updatedCount = await repository.markAllAsRead();

    expect(api.lastPatchPath, 'notifications/read-all');
    expect(api.lastPatchData, isNull);
    expect(updatedCount, 5);
  });

  test('propagates API errors to the controller layer', () async {
    const apiError = ApiException('Service unavailable.', statusCode: 503);
    final repository = LaravelNotificationsRepository(
      _FakeApiRequester(getError: apiError),
    );

    await expectLater(repository.getNotifications(), throwsA(same(apiError)));
  });
}

Map<String, dynamic> _notificationJson(
  int id, {
  required int? taskId,
  required bool isRead,
}) {
  return {
    'id': id,
    'user_id': 4,
    'task_id': taskId,
    'type': 'task_assigned',
    'title': 'Task assigned',
    'message': 'A task was assigned to you.',
    'is_read': isRead,
    'created_at': '2026-12-17T10:15:46Z',
  };
}

class _FakeApiRequester implements ApiRequester {
  _FakeApiRequester({this.getData, this.patchData, this.getError});

  final Object? getData;
  final Object? patchData;
  final Object? getError;
  String? lastGetPath;
  String? lastPatchPath;
  Object? lastPatchData;

  @override
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    lastGetPath = path;
    if (getError != null) {
      throw getError!;
    }
    return Response<dynamic>(
      data: getData,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) async {
    lastPatchPath = path;
    lastPatchData = data;
    return Response<dynamic>(
      data: patchData,
      requestOptions: RequestOptions(path: path),
    );
  }

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> delete(String path) => throw UnimplementedError();
}
