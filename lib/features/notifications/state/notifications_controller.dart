import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/notifications_repository.dart';
import '../models/task_notification.dart';

enum NotificationsStatus { loading, loaded, error }

class NotificationsState {
  const NotificationsState({
    required this.status,
    this.notifications = const [],
    this.unreadCount = 0,
    this.errorMessage,
    this.actionError,
    this.isRefreshing = false,
    this.isMarkingAll = false,
    this.pendingIds = const {},
    this.sessionExpired = false,
  });

  final NotificationsStatus status;
  final List<TaskNotification> notifications;
  final int unreadCount;
  final String? errorMessage;
  final String? actionError;
  final bool isRefreshing;
  final bool isMarkingAll;
  final Set<int> pendingIds;
  final bool sessionExpired;
}

class NotificationsController extends ChangeNotifier {
  NotificationsController(this._repository);

  final NotificationsRepository _repository;

  NotificationsState _state = const NotificationsState(
    status: NotificationsStatus.loading,
  );
  NotificationsState get state => _state;

  bool _isLoading = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    final previous = _state;
    final hasLoaded = previous.status == NotificationsStatus.loaded;
    _state = NotificationsState(
      status: hasLoaded
          ? NotificationsStatus.loaded
          : NotificationsStatus.loading,
      notifications: previous.notifications,
      unreadCount: previous.unreadCount,
      isRefreshing: hasLoaded,
      isMarkingAll: previous.isMarkingAll,
      pendingIds: previous.pendingIds,
      sessionExpired: previous.sessionExpired,
    );
    _notifyListeners();

    try {
      final feed = await _repository.getNotifications();
      _state = NotificationsState(
        status: NotificationsStatus.loaded,
        notifications: feed.notifications,
        unreadCount: feed.unreadCount,
        isMarkingAll: _state.isMarkingAll,
        pendingIds: _state.pendingIds,
      );
    } on ApiException catch (exception) {
      _setLoadError(exception.message, hasLoaded, exception.statusCode == 401);
    } on AppException catch (exception) {
      _setLoadError(exception.message, hasLoaded, false);
    } on FormatException {
      _setLoadError(
        'The notifications response could not be read.',
        hasLoaded,
        false,
      );
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  Future<bool> markAsRead(int notificationId) async {
    final index = _state.notifications.indexWhere(
      (notification) => notification.id == notificationId,
    );
    if (index < 0) {
      return false;
    }
    if (_state.notifications[index].isRead) {
      return true;
    }
    if (_state.isMarkingAll || _state.pendingIds.contains(notificationId)) {
      return false;
    }

    final pendingIds = {..._state.pendingIds, notificationId};
    _state = NotificationsState(
      status: _state.status,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: _state.errorMessage,
      isRefreshing: _state.isRefreshing,
      isMarkingAll: _state.isMarkingAll,
      pendingIds: Set.unmodifiable(pendingIds),
      sessionExpired: _state.sessionExpired,
    );
    _notifyListeners();

    try {
      final updated = await _repository.markAsRead(notificationId);
      if (updated.id != notificationId || !updated.isRead) {
        throw const FormatException(
          'The server did not confirm that the notification was read.',
        );
      }

      final notifications = [..._state.notifications];
      final updatedIndex = notifications.indexWhere(
        (notification) => notification.id == notificationId,
      );
      if (updatedIndex >= 0) {
        notifications[updatedIndex] = updated;
      }
      _state = NotificationsState(
        status: _state.status,
        notifications: List.unmodifiable(notifications),
        unreadCount: _state.unreadCount > 0 ? _state.unreadCount - 1 : 0,
        errorMessage: _state.errorMessage,
        isRefreshing: _state.isRefreshing,
        isMarkingAll: _state.isMarkingAll,
        pendingIds: _state.pendingIds,
        sessionExpired: false,
      );
      return true;
    } on ApiException catch (exception) {
      _setActionError(exception.message, exception.statusCode == 401);
    } on AppException catch (exception) {
      _setActionError(exception.message, false);
    } on FormatException {
      _setActionError('The notification update could not be verified.', false);
    } finally {
      _removePending(notificationId);
      _notifyListeners();
    }
    return false;
  }

  Future<bool> markAllAsRead() async {
    if (_state.unreadCount == 0) {
      return true;
    }
    if (_state.isMarkingAll || _state.pendingIds.isNotEmpty) {
      return false;
    }

    _state = NotificationsState(
      status: _state.status,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: _state.errorMessage,
      isRefreshing: _state.isRefreshing,
      isMarkingAll: true,
      pendingIds: _state.pendingIds,
      sessionExpired: _state.sessionExpired,
    );
    _notifyListeners();

    try {
      await _repository.markAllAsRead();
      _state = NotificationsState(
        status: _state.status,
        notifications: List.unmodifiable(
          _state.notifications.map(
            (notification) => notification.copyWith(isRead: true),
          ),
        ),
        unreadCount: 0,
        errorMessage: _state.errorMessage,
        pendingIds: _state.pendingIds,
        sessionExpired: false,
      );
      return true;
    } on ApiException catch (exception) {
      _setActionError(exception.message, exception.statusCode == 401);
    } on AppException catch (exception) {
      _setActionError(exception.message, false);
    } on FormatException {
      _setActionError('The notification update could not be verified.', false);
    } finally {
      _state = NotificationsState(
        status: _state.status,
        notifications: _state.notifications,
        unreadCount: _state.unreadCount,
        errorMessage: _state.errorMessage,
        actionError: _state.actionError,
        isRefreshing: _state.isRefreshing,
        isMarkingAll: false,
        pendingIds: _state.pendingIds,
        sessionExpired: _state.sessionExpired,
      );
      _notifyListeners();
    }
    return false;
  }

  void clearActionError() {
    if (_state.actionError == null) {
      return;
    }
    _state = NotificationsState(
      status: _state.status,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: _state.errorMessage,
      isRefreshing: _state.isRefreshing,
      isMarkingAll: _state.isMarkingAll,
      pendingIds: _state.pendingIds,
      sessionExpired: _state.sessionExpired,
    );
    _notifyListeners();
  }

  void _setLoadError(String message, bool hasLoaded, bool sessionExpired) {
    _state = NotificationsState(
      status: hasLoaded
          ? NotificationsStatus.loaded
          : NotificationsStatus.error,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: message,
      isMarkingAll: _state.isMarkingAll,
      pendingIds: _state.pendingIds,
      sessionExpired: _state.sessionExpired || sessionExpired,
    );
  }

  void _setActionError(String message, bool sessionExpired) {
    _state = NotificationsState(
      status: _state.status,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: _state.errorMessage,
      actionError: message,
      isRefreshing: _state.isRefreshing,
      isMarkingAll: _state.isMarkingAll,
      pendingIds: _state.pendingIds,
      sessionExpired: _state.sessionExpired || sessionExpired,
    );
  }

  void _removePending(int notificationId) {
    final pendingIds = {..._state.pendingIds}..remove(notificationId);
    _state = NotificationsState(
      status: _state.status,
      notifications: _state.notifications,
      unreadCount: _state.unreadCount,
      errorMessage: _state.errorMessage,
      actionError: _state.actionError,
      isRefreshing: _state.isRefreshing,
      isMarkingAll: _state.isMarkingAll,
      pendingIds: Set.unmodifiable(pendingIds),
      sessionExpired: _state.sessionExpired,
    );
  }

  void _notifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
