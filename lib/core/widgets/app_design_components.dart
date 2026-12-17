import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AppTaskStatusTone { pending, inProgress, onHold, completed, cancelled }

enum AppTaskPriorityTone { low, medium, high, urgent }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({super.key, required this.label, required this.tone});

  final String label;
  final AppTaskStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (color, backgroundColor, icon) = switch (tone) {
      AppTaskStatusTone.pending => (
        AppTheme.statusPending,
        AppTheme.statusPendingBackground,
        Icons.schedule_outlined,
      ),
      AppTaskStatusTone.inProgress => (
        AppTheme.statusInProgress,
        AppTheme.statusInProgressBackground,
        Icons.autorenew,
      ),
      AppTaskStatusTone.onHold => (
        AppTheme.statusOnHold,
        AppTheme.statusOnHoldBackground,
        Icons.pause_circle_outline,
      ),
      AppTaskStatusTone.completed => (
        AppTheme.statusCompleted,
        AppTheme.statusCompletedBackground,
        Icons.check_circle_outline,
      ),
      AppTaskStatusTone.cancelled => (
        AppTheme.statusCancelled,
        AppTheme.statusCancelledBackground,
        Icons.cancel_outlined,
      ),
    };
    return _AppSemanticBadge(
      label: label,
      semanticLabel: 'Status: $label',
      color: color,
      backgroundColor: backgroundColor,
      icon: icon,
    );
  }
}

class AppPriorityBadge extends StatelessWidget {
  const AppPriorityBadge({super.key, required this.label, required this.tone});

  final String label;
  final AppTaskPriorityTone tone;

  @override
  Widget build(BuildContext context) {
    final (color, backgroundColor, icon) = switch (tone) {
      AppTaskPriorityTone.low => (
        AppTheme.priorityLow,
        AppTheme.priorityLowBackground,
        Icons.south_outlined,
      ),
      AppTaskPriorityTone.medium => (
        AppTheme.priorityMedium,
        AppTheme.priorityMediumBackground,
        Icons.drag_handle,
      ),
      AppTaskPriorityTone.high => (
        AppTheme.priorityHigh,
        AppTheme.priorityHighBackground,
        Icons.north_outlined,
      ),
      AppTaskPriorityTone.urgent => (
        AppTheme.priorityUrgent,
        AppTheme.priorityUrgentBackground,
        Icons.priority_high,
      ),
    };
    return _AppSemanticBadge(
      label: label,
      semanticLabel: 'Priority: $label',
      color: color,
      backgroundColor: backgroundColor,
      icon: icon,
    );
  }
}

class _AppSemanticBadge extends StatelessWidget {
  const _AppSemanticBadge({
    required this.label,
    required this.semanticLabel,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final String semanticLabel;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.large),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
    if (trailing == null) {
      return heading;
    }
    return Row(
      children: [
        Expanded(child: heading),
        const SizedBox(width: AppSpacing.sm),
        trailing!,
      ],
    );
  }
}

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: AppTheme.secondaryText),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.actionLabel = 'Retry',
  });

  final String message;
  final VoidCallback onRetry;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 36, color: AppTheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
