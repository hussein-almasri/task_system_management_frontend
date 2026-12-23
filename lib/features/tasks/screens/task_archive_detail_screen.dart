import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';

class TaskArchiveDetailScreen extends StatefulWidget {
  const TaskArchiveDetailScreen({
    super.key,
    required this.archiveId,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final int archiveId;
  final AuthUser user;
  final TaskManagementRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<TaskArchiveDetailScreen> createState() => _TaskArchiveDetailScreenState();
}

class _TaskArchiveDetailScreenState extends State<TaskArchiveDetailScreen> {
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
      final detail = await widget.repository.getArchiveDetail(widget.archiveId);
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
      debugPrint('ArchiveDetail ApiException: message=${exception.message}, statusCode=${exception.statusCode}');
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
      debugPrint('ArchiveDetail AppException: message=${exception.message}');
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(context, exception.message);
        _isLoading = false;
      });
    } on FormatException catch (exception) {
      debugPrint('ArchiveDetail FormatException: message=${exception.message}');
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(context, exception.message);
        _isLoading = false;
      });
    } catch (exception, stackTrace) {
      debugPrint('ArchiveDetail unexpected exception: $exception\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _errorMessage = localizedError(context, exception.toString());
        _isLoading = false;
      });
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401) {
      unawaited(widget.onLogout());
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
      return Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context).archiveDetail),
        ),
        body: const Center(child: Text('Archive not found')),
      );
    }

    final archive = _archive!;
    final l10n = AppLocalizations.of(context);
    final formattedArchivedAt = archive.archivedAt != null
        ? intl.DateFormat.yMMMd().format(archive.archivedAt!.toLocal())
        : '';
    final formattedCreatedAt = archive.taskCreatedAt != null
        ? intl.DateFormat.yMMMd().format(archive.taskCreatedAt!.toLocal())
        : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.archiveDetail),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                                archive.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${l10n.archiveTask} #${archive.id}',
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
                          '${l10n.archiveArchived}: $formattedArchivedAt',
                          style: TextStyle(
                            color: AppTheme.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    if (archive.sourceDepartmentId != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.business, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            archive.departmentName,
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
                          '${l10n.archiveArchiver}: ${archive.archiverName}',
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.archiveDetail,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      icon: Icons.task_outlined,
                      label: l10n.archiveStatus,
                      value: archive.status,
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.star_outlined,
                      label: l10n.archivePriority,
                      value: archive.priority,
                    ),
                    _buildInfoRow(
                      context,
                      icon: Icons.calendar_today_outlined,
                      label: l10n.archiveCreated,
                      value: formattedCreatedAt,
                    ),
                    if (archive.dueDate != null) ...[
                      _buildInfoRow(
                        context,
                        icon: Icons.date_range_outlined,
                        label: 'Due date',
                        value: intl.DateFormat.yMMMd()
                            .format(archive.dueDate!.toLocal()),
                      ),
                    ],
                    _buildInfoRow(
                      context,
                      icon: Icons.person_outlined,
                      label: 'Created by',
                      value: archive.creatorName,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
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
                            '${l10n.history} (${_history.length})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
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
                            '${l10n.archiveAssignments} (${_assignments.length})',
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
                            '${l10n.archiveComments} (${_comments.length})',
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
                            '${l10n.archiveAttachments} (${_attachments.length})',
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
            if (_history.isEmpty &&
                _assignments.isEmpty &&
                _comments.isEmpty &&
                _attachments.isEmpty) ...[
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
    final formattedDate = entry.eventCreatedAt != null
        ? intl.DateFormat.yMMMd().format(entry.eventCreatedAt!.toLocal())
        : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.history, size: 16, color: AppTheme.secondaryText),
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
    final l10n = AppLocalizations.of(context);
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
                  '${l10n.archiveComment} • ${intl.DateFormat.yMMMd().format(comment.commentCreatedAt!.toLocal())}',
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
    final l10n = AppLocalizations.of(context);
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
                  '${l10n.archiveAttachmentName}: ${attachment.fileName}',
                  style: TextStyle(
                    color: AppTheme.mutedText,
                    fontSize: 11,
                  ),
                ),
                if (attachment.fileType != null) ...[
                  Text(
                    '${l10n.archiveAttachmentType}: ${attachment.fileType}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.fileSize != null) ...[
                  Text(
                    '${l10n.archiveAttachmentSize}: ${attachment.fileSize}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupStatus.isNotEmpty) ...[
                  Text(
                    '${l10n.archiveAttachmentCleanup}: ${attachment.cleanupStatus}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupAttemptedAt != null) ...[
                  Text(
                    '${l10n.archiveAttemptedAt}: ${intl.DateFormat.yMMMd().format(attachment.cleanupAttemptedAt!)}',
                    style: TextStyle(
                      color: AppTheme.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
                if (attachment.cleanupCompletedAt != null) ...[
                  Text(
                    '${l10n.archiveCompletedAt}: ${intl.DateFormat.yMMMd().format(attachment.cleanupCompletedAt!)}',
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