import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:open_filex/open_filex.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_values.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import '../models/task_collaboration.dart';
import 'task_assignment_sheet.dart';
import 'task_form_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({
    super.key,
    required this.taskId,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final int taskId;
  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final _commentFormKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final _editCommentController = TextEditingController();
  ManagedTask? _task;
  List<TaskHistoryEntry> _history = const [];
  List<TaskComment> _comments = const [];
  List<TaskAttachment> _attachments = const [];
  bool _isLoading = true;
  bool _isChangingStatus = false;
  bool _isDeleting = false;
  bool _isLoadingComments = true;
  bool _isLoadingAttachments = true;
  bool _isPostingComment = false;
  bool _isUploadingAttachment = false;
  bool _isUpdatingComment = false;
  int? _deletingCommentId;
  bool _collaborationAccessDenied = false;
  int? _downloadingAttachmentId;
  double? _uploadProgress;
  String? _errorMessage;
  String? _historyError;
  String? _commentsError;
  String? _attachmentsError;
  String? _commentApiError;
  String? _editCommentError;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _commentController.dispose();
    _editCommentController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final task = await widget.repository.getTask(widget.taskId);
      if (!mounted) {
        return;
      }
      setState(() {
        _task = task;
        _isLoading = false;
      });
      await Future.wait([_loadHistory(), _loadComments(), _loadAttachments()]);
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = exception.message;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _historyError = null);
    try {
      final history = await widget.repository.getHistory(widget.taskId);
      if (mounted) {
        setState(() => _history = history);
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() => _historyError = exception.message);
      }
    }
  }

  Future<void> _loadComments() async {
    setState(() {
      _isLoadingComments = true;
      _commentsError = null;
    });
    try {
      final comments = await widget.repository.getComments(widget.taskId);
      if (mounted) {
        setState(() {
          _comments = comments;
          _isLoadingComments = false;
        });
      }
    } on ApiException catch (exception) {
      _handleCollaborationException(exception);
      if (mounted) {
        setState(() {
          _commentsError = exception.message;
          _isLoadingComments = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _commentsError = exception.message;
          _isLoadingComments = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _commentsError = exception.message;
          _isLoadingComments = false;
        });
      }
    }
  }

  Future<void> _loadAttachments() async {
    setState(() {
      _isLoadingAttachments = true;
      _attachmentsError = null;
    });
    try {
      final attachments = await widget.repository.getAttachments(widget.taskId);
      if (mounted) {
        setState(() {
          _attachments = attachments;
          _isLoadingAttachments = false;
        });
      }
    } on ApiException catch (exception) {
      _handleCollaborationException(exception);
      if (mounted) {
        setState(() {
          _attachmentsError = exception.message;
          _isLoadingAttachments = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _attachmentsError = exception.message;
          _isLoadingAttachments = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _attachmentsError = exception.message;
          _isLoadingAttachments = false;
        });
      }
    }
  }

  void _handleCollaborationException(ApiException exception) {
    _handleSessionExpiry(exception);
    if (exception.statusCode == 403 || exception.statusCode == 404) {
      _collaborationAccessDenied = true;
    }
  }

  Future<void> _addComment() async {
    if (_isPostingComment ||
        !(_commentFormKey.currentState?.validate() ?? false)) {
      return;
    }
    final comment = _commentController.text.trim();
    setState(() {
      _isPostingComment = true;
      _commentApiError = null;
    });
    try {
      await widget.repository.addComment(
        taskId: widget.taskId,
        comment: comment,
      );
      if (!mounted) {
        return;
      }
      _commentController.clear();
      await _loadComments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).commentAdded)),
        );
      }
    } on ApiException catch (exception) {
      _handleCollaborationException(exception);
      final fieldError = exception.fieldErrors['comment'];
      if (mounted) {
        setState(() {
          _commentApiError = fieldError == null || fieldError.isEmpty
              ? null
              : fieldError.first;
        });
        if (_commentApiError == null) {
          _showError(exception.message);
        }
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isPostingComment = false);
      }
    }
  }

  bool _canEditOrDeleteComment(TaskComment comment) {
    if (widget.user.role == AppRole.admin) {
      return true;
    }
    return comment.userId == widget.user.id;
  }

  Future<void> _editComment(TaskComment comment) async {
    if (!_canEditOrDeleteComment(comment)) {
      return;
    }
    _editCommentController.text = comment.comment;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).editComment),
        content: TextFormField(
          controller: _editCommentController,
          maxLines: 3,
          maxLength: 2000,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).commentText,
            errorText: _editCommentError,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppLocalizations.of(context).enterComment;
            }
            return null;
          },
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: _isUpdatingComment
                ? null
                : () {
                    if (_editCommentController.text.trim().isEmpty) {
                      setState(() {
                        _editCommentError =
                            AppLocalizations.of(context).enterComment;
                      });
                      return;
                    }
                    Navigator.pop(context, true);
                  },
            child: Text(AppLocalizations.of(context).save),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _performUpdateComment(comment);
    }
  }

  Future<void> _performUpdateComment(TaskComment comment) async {
    final trimmed = _editCommentController.text.trim();
    setState(() {
      _isUpdatingComment = true;
      _editCommentError = null;
    });
    try {
      await widget.repository.updateComment(
        taskId: widget.taskId,
        commentId: comment.id,
        comment: trimmed,
      );
      _editCommentController.clear();
      if (mounted) {
        await _loadComments();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).commentUpdated),
          ),
        );
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _editCommentError = exception.message;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingComment = false);
      }
    }
  }

  Future<void> _confirmDeleteComment(TaskComment comment) async {
    if (!_canEditOrDeleteComment(comment)) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteComment),
        content: Text(AppLocalizations.of(context).deleteCommentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _performDeleteComment(comment);
    }
  }

  Future<void> _performDeleteComment(TaskComment comment) async {
    setState(() {
      _deletingCommentId = comment.id;
    });
    try {
      await widget.repository.deleteComment(
        taskId: widget.taskId,
        commentId: comment.id,
      );
      if (mounted) {
        await _loadComments();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).commentDeleted),
          ),
        );
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _deletingCommentId = null);
      }
    }
  }

  Future<void> _pickAndUploadAttachment() async {
    if (_isUploadingAttachment || !_canCollaborate) {
      return;
    }
    setState(() {
      _isUploadingAttachment = true;
      _uploadProgress = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: LaravelTaskManagementRepository
            .allowedAttachmentExtensions
            .toList(growable: false),
      );
      if (files.isEmpty) {
        return;
      }
      final file = files.first;
      final extension = file.extension?.toLowerCase();
      if (extension == null ||
          !LaravelTaskManagementRepository.allowedAttachmentExtensions.contains(
            extension,
          )) {
        _showError('This file type is not supported.');
        return;
      }
      final size = await file.length();
      if (size == null) {
        _showError('The selected file size could not be determined.');
        return;
      }
      if (size > LaravelTaskManagementRepository.maxAttachmentBytes) {
        _showError('Attachments must be 10 MB or smaller.');
        return;
      }
      final filePath = file.path;
      if (filePath == null) {
        _showError('The selected file could not be accessed on this device.');
        return;
      }

      await widget.repository.uploadAttachment(
        taskId: widget.taskId,
        filePath: filePath,
        fileName: file.name,
        onSendProgress: (sent, total) {
          if (mounted) {
            setState(() {
              _uploadProgress = total > 0
                  ? (sent / total).clamp(0, 1).toDouble()
                  : null;
            });
          }
        },
      );
      await _loadAttachments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).attachmentUploaded),
          ),
        );
      }
    } on PlatformException catch (exception) {
      if (mounted) {
        _showError(exception.message ?? 'The file picker could not be opened.');
      }
    } on ApiException catch (exception) {
      _handleCollaborationException(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } on Exception {
      if (mounted) {
        _showError('The attachment could not be uploaded.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingAttachment = false;
          _uploadProgress = null;
        });
      }
    }
  }

  Future<void> _downloadAndOpenAttachment(TaskAttachment attachment) async {
    if (_downloadingAttachmentId != null) {
      return;
    }
    setState(() => _downloadingAttachmentId = attachment.id);
    try {
      final downloaded = await widget.repository.downloadAttachment(
        taskId: widget.taskId,
        attachment: attachment,
      );
      final openResult = await OpenFilex.open(
        downloaded.path,
        type: attachment.mimeType,
      );
      if (openResult.type != ResultType.done && mounted) {
        _showError(openResult.message);
      }
    } on PlatformException catch (exception) {
      if (mounted) {
        _showError(
          exception.message ?? 'The downloaded file could not be opened.',
        );
      }
    } on ApiException catch (exception) {
      _handleCollaborationException(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } on Exception {
      if (mounted) {
        _showError('The attachment could not be downloaded or opened.');
      }
    } finally {
      if (mounted) {
        setState(() => _downloadingAttachmentId = null);
      }
    }
  }

  bool get _canCollaborate {
    final task = _task;
    return task != null &&
        !_collaborationAccessDenied &&
        canAccessTaskCollaboration(widget.user, task);
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401 && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _changeStatus(TaskStatus? status) async {
    final task = _task;
    if (task == null || status == null || status == task.status) {
      return;
    }
    setState(() => _isChangingStatus = true);
    try {
      await widget.repository.updateStatus(task.id, status);
      await _load();
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } on FormatException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isChangingStatus = false);
      }
    }
  }

  Future<void> _editTask() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
          task: task,
        ),
      ),
    );
    if (updated == true) {
      await _load();
    }
  }

  Future<void> _manageAssignments() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TaskAssignmentSheet(
        task: task,
        user: widget.user,
        repository: widget.repository,
        userManagementRepository: widget.userManagementRepository,
        onLogout: widget.onLogout,
      ),
    );
    if (updated == true) {
      await _load();
    }
  }

  Future<void> _confirmDelete() async {
    final task = _task;
    if (task == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteTaskConfirm),
        content: Text(
          '“${task.title}” will be removed from task lists. '
          'Its history and related records will be retained.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).deleteTask),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    setState(() => _isDeleting = true);
    try {
      await widget.repository.deleteTask(task.id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        _showError(exception.message);
      }
    } on AppException catch (exception) {
      if (mounted) {
        _showError(exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final canManage = canManageTasks(widget.user);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).taskDetails),
        actions: [
          if (task != null && canManage)
            IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Manage assignees'),
              onPressed: _manageAssignments,
              icon: const Icon(Icons.group_add_outlined),
            ),
          if (task != null && canManage)
            IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Edit task'),
              onPressed: _isDeleting ? null : _editTask,
              icon: const Icon(Icons.edit_outlined),
            ),
          if (task != null && canManage)
            IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Delete task'),
              onPressed: _isDeleting ? null : _confirmDelete,
              icon: _isDeleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading && task == null
            ? Center(child: CircularProgressIndicator())
            : _errorMessage != null && task == null
            ? _DetailsMessage(message: _errorMessage!, onRetry: _load)
            : task == null
            ? Center(child: Text(AppLocalizations.of(context).noTaskFound))
            : _buildDetails(task),
      ),
    );
  }

  Widget _buildDetails(ManagedTask task) {
    final canManage = canManageTasks(widget.user);
    final canChangeStatus = canUpdateTaskStatus(widget.user, task);
    final transitions = taskStatusTransitions[task.status] ?? const [];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          task.title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppStatusBadge(
              label: AppLocalizations.of(context).taskStatus(task.status),
              tone: _statusTone(task.status),
            ),
            AppPriorityBadge(
              label: AppLocalizations.of(context).prioritySuffix(
                AppLocalizations.of(context).taskPriority(task.priority),
              ),
              tone: _priorityTone(task.priority),
            ),
            if (_isTaskOverdue(task))
              AppPriorityBadge(
                label: AppLocalizations.of(context)
                    .fromEnglishSource('Overdue'),
                tone: AppTaskPriorityTone.urgent,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (canChangeStatus)
          DropdownButtonFormField<TaskStatus>(
            key: ValueKey('status-${task.id}-${task.status.apiValue}'),
            initialValue: task.status,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)
                  .fromEnglishSource('Update status'),
            ),
            items: [
              DropdownMenuItem<TaskStatus>(
                value: task.status,
                child: Text(
                  AppLocalizations.of(context).taskStatus(task.status),
                ),
              ),
              ...transitions.map(
                (status) => DropdownMenuItem<TaskStatus>(
                  value: status,
                  child: Text(AppLocalizations.of(context).taskStatus(status)),
                ),
              ),
            ],
            onChanged: _isChangingStatus ? null : _changeStatus,
          ),
        const SizedBox(height: 20),
        _SectionCard(
          title: AppLocalizations.of(context).description,
          children: [Text(task.description)],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: AppLocalizations.of(context)
              .fromEnglishSource('Task information'),
          children: [
            _InfoRow(
              label: AppLocalizations.of(context)
                  .fromEnglishSource('Department'),
              value: task.department?.name ?? 'Unavailable',
            ),
            _InfoRow(
              label: AppLocalizations.of(context)
                  .fromEnglishSource('Created by'),
              value: task.creator?.name ?? 'Unavailable',
            ),
            _InfoRow(
              label: AppLocalizations.of(context).created,
              value: _formatDateTime(context, task.createdAt),
            ),
            _InfoRow(
              label: AppLocalizations.of(context).dueDate,
              value: _formatDate(context, task.dueDate),
            ),
            if (task.isCompleted && task.completedAt != null) ...[
              _InfoRow(
                label: AppLocalizations.of(context).completedAt,
                value: _formatDateTime(context, task.completedAt),
              ),
            ],
            if (task.commentsCount != null)
              _InfoRow(
                label: AppLocalizations.of(context)
                    .fromEnglishSource('Comments'),
                value: task.commentsCount.toString(),
              ),
            if (task.attachmentsCount != null)
              _InfoRow(
                label: AppLocalizations.of(context)
                    .fromEnglishSource('Attachments'),
                value: task.attachmentsCount.toString(),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: AppLocalizations.of(context)
              .fromEnglishSource('Assigned users'),
          trailing: canManage
              ? TextButton.icon(
                  onPressed: _manageAssignments,
                  icon: const Icon(Icons.manage_accounts_outlined),
                  label: Text(AppLocalizations.of(context).manage),
                )
              : null,
          children: task.assignments.isEmpty
              ? [Text(AppLocalizations.of(context).noAssignments)]
              : task.assignments
                    .map((assignment) {
                      final name =
                          assignment.user?.name ?? 'User ${assignment.userId}';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          assignment.isResponsible
                              ? Icons.star
                              : Icons.person_outline,
                          color: assignment.isResponsible
                              ? AppTheme.navyLight
                              : AppTheme.mutedText,
                        ),
                        title: Text(name),
                        subtitle: assignment.user?.email == null
                            ? null
                            : Text(assignment.user!.email!),
                        trailing: assignment.isResponsible
                            ? Chip(
                                label: Text(
                                  AppLocalizations.of(context).responsible,
                                ),
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                      );
                    })
                    .toList(growable: false),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: AppLocalizations.of(context).fromEnglishSource('History'),
          children: [
            if (_historyError != null)
              _HistoryError(message: _historyError!, onRetry: _loadHistory)
            else if (_history.isEmpty)
              Text(AppLocalizations.of(context).noTaskHistory)
            else
              ..._history.map(_buildHistoryEntry),
          ],
        ),
        const SizedBox(height: 14),
        _buildCommentsSection(),
        const SizedBox(height: 14),
        _buildAttachmentsSection(),
      ],
    );
  }

  Widget _buildCommentsSection() {
    final canComment = _canCollaborate;
    return _SectionCard(
      title: AppLocalizations.of(context).fromEnglishSource('Comments'),
      trailing: IconButton(
        tooltip: AppLocalizations.of(context)
            .fromEnglishSource('Refresh comments'),
        onPressed: _isLoadingComments ? null : _loadComments,
        icon: const Icon(Icons.refresh),
      ),
      children: [
        if (_isLoadingComments)
          Center(child: CircularProgressIndicator())
        else if (_commentsError != null)
          _CollaborationError(
            message: _commentsError!,
            retryLabel: 'Retry comments',
            onRetry: _loadComments,
          )
        else if (_comments.isEmpty)
          Text(AppLocalizations.of(context).noComments)
        else
          ..._comments.map(_buildComment),
        if (canComment) ...[
          const Divider(height: 24),
          Form(
            key: _commentFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _commentController,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)
                        .fromEnglishSource('Add a comment'),
                    alignLabelWithHint: true,
                    errorText: _commentApiError,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a comment.';
                    }
                    return value.trim().length > 2000
                        ? 'Comments must be 2,000 characters or fewer.'
                        : null;
                  },
                  onChanged: (_) {
                    if (_commentApiError != null) {
                      setState(() => _commentApiError = null);
                    }
                  },
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    onPressed: _isPostingComment ? null : _addComment,
                    icon: _isPostingComment
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(AppLocalizations.of(context).postComment),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildComment(TaskComment comment) {
    final canManage = _canEditOrDeleteComment(comment);
    final isDeleting = _deletingCommentId == comment.id;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFEAF0F7),
        child: Text(
          _initialFor(comment.user?.name ?? 'U'),
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(comment.user?.name ?? 'User ${comment.userId}'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(comment.comment),
            if (comment.createdAt != null) ...[
              const SizedBox(height: 4),
              Text(
                _formatDateTimeWithTime(context, comment.createdAt!),
                style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      trailing: canManage
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: AppLocalizations.of(context).editCommentTooltip,
                  onPressed: _isUpdatingComment || isDeleting
                      ? null
                      : () => _editComment(comment),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).deleteCommentTooltip,
                  onPressed: _isUpdatingComment || isDeleting
                      ? null
                      : () => _confirmDeleteComment(comment),
                  icon: isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildAttachmentsSection() {
    final canUpload = _canCollaborate;
    return _SectionCard(
      title: AppLocalizations.of(context).fromEnglishSource('Attachments'),
      trailing: canUpload
          ? IconButton(
              tooltip: AppLocalizations.of(context)
                  .fromEnglishSource('Upload attachment'),
              onPressed: _isUploadingAttachment
                  ? null
                  : _pickAndUploadAttachment,
              icon: _isUploadingAttachment
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.attach_file),
            )
          : null,
      children: [
        if (_isUploadingAttachment) ...[
          LinearProgressIndicator(value: _uploadProgress),
          const SizedBox(height: 8),
          Text(
            _uploadProgress == null
                ? 'Uploading attachment...'
                : 'Uploading ${(100 * _uploadProgress!).round()}%',
            style: const TextStyle(color: AppTheme.mutedText),
          ),
        ],
        if (_isLoadingAttachments)
          Center(child: CircularProgressIndicator())
        else if (_attachmentsError != null)
          _CollaborationError(
            message: _attachmentsError!,
            retryLabel: 'Retry attachments',
            onRetry: _loadAttachments,
          )
        else if (_attachments.isEmpty)
          Text(AppLocalizations.of(context).noAttachments)
        else
          ..._attachments.map(_buildAttachment),
      ],
    );
  }

  Widget _buildAttachment(TaskAttachment attachment) {
    final isDownloading = _downloadingAttachmentId == attachment.id;
    final fileType =
        attachment.mimeType ??
        _fileExtension(attachment.fileName).toUpperCase();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(
        Icons.insert_drive_file_outlined,
        color: AppTheme.navyLight,
      ),
      title: Text(
        attachment.fileName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          fileType,
          _formatFileSize(attachment.fileSize),
          if (attachment.uploader != null) 'By ${attachment.uploader!.name}',
          if (attachment.createdAt != null)
            _formatDateTimeWithTime(context, attachment.createdAt!),
        ].join(' · '),
      ),
      trailing: IconButton(
        tooltip: 'Download and open ${attachment.fileName}',
        onPressed: _downloadingAttachmentId != null
            ? null
            : () => _downloadAndOpenAttachment(attachment),
        icon: isDownloading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_outlined),
      ),
    );
  }

  Widget _buildHistoryEntry(TaskHistoryEntry entry) {
    final userName = entry.user?.name;
    final beforeAfter = [?entry.oldValue, ?entry.newValue].join(' → ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history, color: AppTheme.navyLight),
      title: Text(_localizedAction(context, entry.action)),
      subtitle: Text(
        [?userName, if (beforeAfter.isNotEmpty) beforeAfter].join(' · '),
      ),
      trailing: entry.createdAt == null
          ? null
          : Text(_formatDate(context, entry.createdAt)),
    );
  }
}

AppTaskStatusTone _statusTone(TaskStatus status) => switch (status) {
  TaskStatus.pending => AppTaskStatusTone.pending,
  TaskStatus.inProgress => AppTaskStatusTone.inProgress,
  TaskStatus.onHold => AppTaskStatusTone.onHold,
  TaskStatus.completed => AppTaskStatusTone.completed,
  TaskStatus.cancelled => AppTaskStatusTone.cancelled,
};

AppTaskPriorityTone _priorityTone(TaskPriority priority) => switch (priority) {
  TaskPriority.low => AppTaskPriorityTone.low,
  TaskPriority.medium => AppTaskPriorityTone.medium,
  TaskPriority.high => AppTaskPriorityTone.high,
  TaskPriority.urgent => AppTaskPriorityTone.urgent,
};

bool _isTaskOverdue(ManagedTask task) {
  final dueDate = task.dueDate;
  if (dueDate == null ||
      task.status == TaskStatus.completed ||
      task.status == TaskStatus.cancelled) {
    return false;
  }
  final due = dueDate.toLocal();
  final now = DateTime.now();
  return DateTime(
    due.year,
    due.month,
    due.day,
  ).isBefore(DateTime(now.year, now.month, now.day));
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.mutedText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsMessage extends StatelessWidget {
  const _DetailsMessage({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(AppLocalizations.of(context).retry),
        ),
      ],
    );
  }
}

class _CollaborationError extends StatelessWidget {
  const _CollaborationError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(retryLabel),
        ),
      ],
    );
  }
}

String _initialFor(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
}

String _fileExtension(String fileName) {
  final separator = fileName.lastIndexOf('.');
  return separator < 0 ? '' : fileName.substring(separator + 1);
}

String _formatFileSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String _formatDate(BuildContext context, DateTime? date) {
  if (date == null) {
    return AppLocalizations.of(context).notSet;
  }
  return intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
      .format(date.toLocal());
}

String _formatDateTimeWithTime(BuildContext context, DateTime date) {
  return intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
      .add_jm()
      .format(date.toLocal());
}

String _formatDateTime(BuildContext context, DateTime? date) {
  if (date == null) {
    return AppLocalizations.of(context).unknownError;
  }
  return _formatDate(context, date);
}

String _localizedAction(BuildContext context, String action) {
  final l10n = AppLocalizations.of(context);
  return switch (action) {
    'created' => l10n.taskCreatedAction,
    'updated' => l10n.taskUpdatedAction,
    'status_changed' => l10n.statusChangedAction,
    'assigned' => l10n.taskAssignedAction,
    'comment_added' => l10n.commentAddedAction,
    'attachment_uploaded' => l10n.attachmentAddedAction,
    _ => l10n.taskUpdatedAction,
  };
}
