import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl' as intl;
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/core/network/api_endpoints.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/core/widgets/app_design_components.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';

class TaskArchiveDetailScreen extends StatefulWidget {
  const TaskArchiveDetailScreen({
    super.key,
    required int archiveId,
    required AuthUser user,
    required TaskManagementRepository repository,
  })  : _archiveId = archiveId,
        _user = user,
        _repository = repository;

  final int _archiveId;
  final AuthUser _user;
  final TaskManagementRepository _repository;

  @override
  State<TaskArchiveDetailScreen> createState() => _TaskArchiveDetailScreenState();
}

class _TaskArchiveDetailScreenState extends State<TaskArchiveDetailScreen>
    with SingleTickerProviderStateMixin {
  Archive? _archive;
  List<ArchiveHistoryEntry> _history = [];
  List<ArchiveAssignment> _assignments = [];
  List<ArchiveComment> _comments = [];
  List<ArchiveAttachment> _attachments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_loadArchive());
  }

  Future<void> _loadArchive() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final detail = await _repository.getArchiveDetail(widget._archiveId);
      if (!mounted) return;
      setState(() {
        _archive = detail.archive;
        _history = detail.loadedHistory;
        _assignments = detail.loadedAssignments;
        _comments = detail.loadedComments;
        _attachments = detail.loadedAttachments;
        _isLoading = false;
      });
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(
          context,
          exception.message,
          statusCode: exception.statusCode,
        );
        _isLoading = false;
      });
    } on AppException catch (exception) {
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(context, exception.message);
        _isLoading = false;
      });
    } on FormatException catch (exception) {
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(context, exception.message);
        _isLoading = false;
      });
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401) {
      unawaited(widget._onLogout());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_archive == null && _isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).archiveDetail),
        ),
        body: const Center(child: AppLoadingState()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).archiveDetail),
        ),
        body: Center(
          child: AppErrorState(
            message: _errorMessage!,
            actionLabel: AppLocalizations.of(context).tryAgain,
            onRetry: () => unawaited(_loadArchive()),
          ),
        ),
      );
    }

    if (_archive == null) {
      return const Scaffold(
        appBar: AppBar(title: Text('Archive Details')),
        body: Center(child: Text('Archive not found')),
      );
    }

    final formattedArchivedAt = intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
        .format(_archive!.archivedAt.toLocal());
    final formattedCreatedAt = intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
        .format(_archive!.taskCreatedAt.toLocal());

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).archiveDetail),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Archive header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.archive_outlined),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _archive!.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${AppLocalizations.of(context).archiveTask} #${_archive!.id}',
                                style: TextStyle(
                                  color: AppTheme.secondaryText,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${AppLocalizations.of(context).archiveArchived}: $formattedArchivedAt',
                          style: TextStyle(
                            color: AppTheme.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    if (_archive!.sourceDepartmentId != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.department, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${AppLocalizations.of(context).sourceDepartment}: ${_archive!.departmentName}',
                            style: TextStyle(
                              color: AppTheme.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${AppLocalizations.of(context).archiveArchiver}: ${_archive!.archiverName}',
                          style: TextStyle(
                            color: AppTheme.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Task info snapshot
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).archiveDetail,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      icon: Icons.task_outlined,
                      label: 'Status',
                      value: AppLocalizations.of(context)
                          .taskStatus(_archive!.status),
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.star_outlined,
                      label: 'Priority',
                      value: AppLocalizations.of(context)
                          .taskPriority(_archive!.priority),
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.calendar_today_outlined,
                      label: 'Created',
                      value: intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
                          .format(_archive!.taskCreatedAt.toLocal()),
                    ),
                    if (_archive!.dueDate != null) ...[
                      _buildInfoRow(
                        context,
                        icon: Icons.date_range_outlined,
                        label: 'Due date',
                        value: intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
                            .format(_archive!.dueDate!.toLocal()),
                      ),
                    ],
                    _buildInfoRow(
                      context,
                      icon: Icons.person_outlined,
                      label: 'Created by',
                      value: _archive!.creatorName,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // History
            if (_history.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context).history} (${_history.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'View all',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._history.map((entry) => _buildHistoryEntry(entry)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Assignments
            if (_assignments.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context).archiveAssignments} (${_assignments.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._assignments.map((assignment) => _buildAssignmentRow(assignment)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Comments
            if (_comments.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context).archiveComments} (${_comments.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._comments.map((comment) => _buildCommentRow(comment)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Attachments
            if (_attachments.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context).archiveAttachments} (${_attachments.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._attachments.map((attachment) => _buildAttachmentRow(attachment)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Empty states
            if (_history.isEmpty && _assignments.isEmpty && _comments.isEmpty && _attachments.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No additional details available.'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.secondaryText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryEntry(ArchiveHistoryEntry entry) {
    final formattedDate = intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag())
        .format(entry.eventCreatedAt.toLocal());
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons_history, size: 16, color: AppTheme.secondaryText),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.action,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  '($formattedDate)',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentRow(ArchiveAssignment assignment) {
    final userName = assignment.user?.name ?? 'Unassigned';
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.person_outlined, size: 16, color: AppTheme.secondaryText),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 1),
                Text(
                  assignment.isResponsible
                      ? 'Responsible'
                      : 'Assigned',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentRow(ArchiveComment comment) {
    final isDeleted = comment.commentDeletedAt != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.comment_outlined, size: 16, color: AppTheme.secondaryText),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.comment,
                  style: TextStyle(
                    fontSize: 13,
                    decoration: isDeleted ? TextDecoration.lineThrough : null,
                    color: isDeleted ? AppTheme.mutedText : AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${AppLocalizations.of(context).archiveComment} • ${intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag()).format(comment.commentCreatedAt.toLocal())}',
                  style: TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentRow(ArchiveAttachment attachment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.attach_file_outlined, size: 16, color: AppTheme.secondaryText),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                ),
                const SizedBox(height: 1),
                Text(
                  '${AppLocalizations.of(context).archiveAttachmentName}: ${attachment.fileName}',
                  style: TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                  ),
                ),
                if (attachment.fileType != null) ...[
                  Text(
                    '${AppLocalizations.of(context).archiveAttachmentType}: ${attachment.fileType}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.fileSize != null) ...[
                  Text(
                    '${AppLocalizations.of(context).archiveAttachmentSize}: ${attachment.fileSize}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupStatus.isNotEmpty) ...[
                  Text(
                    '${AppLocalizations.of(context).archiveAttachmentCleanup}: ${attachment.cleanupStatus}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupAttempts > 0) ...[
                  Text(
                    '${AppLocalizations.of(context).archiveAttemptedAt}: ${intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag()).format(attachment.cleanupAttemptedAt!)}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupCompletedAt != null) ...[
                  Text(
                    '${AppLocalizations.of(context).archiveCompletedAt}: ${intl.DateFormat.yMMMd(intl.Locale('en').toLanguageTag()).format(attachment.cleanupCompletedAt!)}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}