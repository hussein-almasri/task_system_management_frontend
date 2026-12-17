import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/models/auth_user.dart';
import '../../tasks/data/task_management_repository.dart';
import '../../tasks/screens/task_details_screen.dart';
import '../../users/data/user_management_repository.dart';
import '../models/task_notification.dart';
import '../state/notifications_controller.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.user,
    required this.taskManagementRepository,
    required this.userManagementRepository,
    required this.onLogout,
    this.loadOnOpen = true,
  });

  final NotificationsController controller;
  final AuthUser user;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;
  final bool loadOnOpen;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(widget.controller.load());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).notifications),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context).markAllRead,
                onPressed:
                    state.unreadCount == 0 ||
                        state.isMarkingAll ||
                        state.pendingIds.isNotEmpty
                    ? null
                    : _markAllAsRead,
                icon: state.isMarkingAll
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.done_all),
              ),
            ],
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  Widget _buildBody(NotificationsState state) {
    if (state.status == NotificationsStatus.loading) {
      return Center(child: CircularProgressIndicator());
    }

    if (state.status == NotificationsStatus.error) {
      return RefreshIndicator(
        onRefresh: widget.controller.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 100),
            _ErrorNotice(
              message:
                  state.errorMessage ??
                  AppLocalizations.of(context).notificationsUnavailable,
              onRetry: widget.controller.load,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context).unreadCount(state.unreadCount),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          if (state.isRefreshing) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (state.errorMessage != null) ...[
            const SizedBox(height: 12),
            _ErrorNotice(
              message: state.errorMessage!,
              onRetry: widget.controller.load,
            ),
          ],
          if (state.actionError != null) ...[
            const SizedBox(height: 12),
            _ActionErrorNotice(
              message: state.actionError!,
              onDismiss: widget.controller.clearActionError,
            ),
          ],
          const SizedBox(height: 16),
          if (state.notifications.isEmpty)
            const _EmptyNotifications()
          else
            for (final notification in state.notifications) ...[
              _NotificationTile(
                notification: notification,
                isPending: state.pendingIds.contains(notification.id),
                isDisabled:
                    state.isMarkingAll ||
                    state.pendingIds.contains(notification.id),
                onTap: () => _openNotification(notification),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Future<void> _openNotification(TaskNotification notification) async {
    if (!notification.isRead) {
      final markedRead = await widget.controller.markAsRead(notification.id);
      if (!markedRead) {
        _showActionError();
        return;
      }
    }

    if (!mounted || notification.taskId == null) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailsScreen(
          taskId: notification.taskId!,
          user: widget.user,
          repository: widget.taskManagementRepository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
  }

  Future<void> _markAllAsRead() async {
    final markedRead = await widget.controller.markAllAsRead();
    if (!markedRead) {
      _showActionError();
    }
  }

  void _showActionError() {
    final message = widget.controller.state.actionError;
    if (!mounted || message == null) {
      return;
    }
    widget.controller.clearActionError();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.isPending,
    required this.isDisabled,
    required this.onTap,
  });

  final TaskNotification notification;
  final bool isPending;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;
    final date = notification.createdAt?.toLocal();
    final formattedDate = date == null
        ? AppLocalizations.of(context).dateUnavailable
        : '${MaterialLocalizations.of(context).formatMediumDate(date)}, '
              '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date))}';

    return Card(
      elevation: 0,
      color: unread ? AppTheme.informationBackground : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: unread
              ? AppTheme.information.withValues(alpha: 0.24)
              : AppTheme.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: isPending
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        unread ? Icons.circle : Icons.circle_outlined,
                        size: 12,
                        color: unread ? AppTheme.navy : AppTheme.mutedText,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formattedDate,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppTheme.mutedText),
                    ),
                  ],
                ),
              ),
              if (notification.taskId != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  color: AppTheme.mutedText,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          const Icon(
            Icons.notifications_none,
            size: 42,
            color: AppTheme.mutedText,
          ),
          const SizedBox(height: 14),
          Text(
            AppLocalizations.of(context).noNotifications,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).newNotificationsAppear,
            style: TextStyle(color: AppTheme.mutedText),
          ),
        ],
      ),
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFB42318), size: 32),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionErrorNotice extends StatelessWidget {
  const _ActionErrorNotice({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: onDismiss,
          child: Text(AppLocalizations.of(context).dismiss),
        ),
      ],
    );
  }
}
