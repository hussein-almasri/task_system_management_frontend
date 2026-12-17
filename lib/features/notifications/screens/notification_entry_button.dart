import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

import '../../auth/models/auth_user.dart';
import '../../tasks/data/task_management_repository.dart';
import '../../users/data/user_management_repository.dart';
import '../data/notifications_repository.dart';
import '../state/notifications_controller.dart';
import 'notifications_screen.dart';

class NotificationEntryButton extends StatefulWidget {
  const NotificationEntryButton({
    super.key,
    required this.repository,
    required this.user,
    required this.taskManagementRepository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final NotificationsRepository repository;
  final AuthUser user;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<NotificationEntryButton> createState() =>
      _NotificationEntryButtonState();
}

class _NotificationEntryButtonState extends State<NotificationEntryButton> {
  late final NotificationsController _controller;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = NotificationsController(widget.repository)
      ..addListener(_handleControllerState);
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleControllerState)
      ..dispose();
    super.dispose();
  }

  void _handleControllerState() {
    if (_controller.state.sessionExpired && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final unreadCount = _controller.state.unreadCount;
        final icon = const Icon(Icons.notifications_none);
        return IconButton(
          tooltip: AppLocalizations.of(context)
              .fromEnglishSource('Notifications'),
          onPressed: _openNotifications,
          icon: unreadCount == 0
              ? icon
              : Badge.count(count: unreadCount, child: icon),
        );
      },
    );
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          controller: _controller,
          user: widget.user,
          taskManagementRepository: widget.taskManagementRepository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
  }
}
