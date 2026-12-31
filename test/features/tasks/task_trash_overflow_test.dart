import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_trash_screen.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

// Captures RenderFlex "overflowed by N pixels" messages from debugPrint.
// RenderFlex overflow does not throw an exception, so debugPrint is the only
// reliable way to assert that no layout overflow occurs.
class _OverflowCapture {
  final List<String> messages = <String>[];
  void Function(String?, {int? wrapWidth})? _previous;

  void start() {
    _previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        messages.add(message);
      }
      _previous?.call(message, wrapWidth: wrapWidth);
    };
  }

  void stop() {
    debugPrint = _previous!;
  }
}

List<String> overflowMessages(_OverflowCapture capture) =>
    capture.messages.where((m) => m.contains('overflowed')).toList();

void main() {
  group('deleted tasks card overflow (English LTR)', () {
    testWidgets('no right overflow at 360dp LTR', (tester) async {
      final capture = _OverflowCapture()..start();
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(capture.stop);

      final repository = _TrashTaskRepository(
        tasks: [
          _longTask(
            id: 1,
            title:
                'A very long task title that needs to wrap on narrow screens',
            responsibleName: 'A Very Long Responsible Person Name',
            departmentName: 'Operations',
          ),
        ],
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          locale: const Locale('en'),
          home: TaskTrashScreen(
            user: _admin,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      debugPrint('EN trash overflow messages: ${overflowMessages(capture)}');

      // No RenderFlex overflow on the narrow English screen.
      expect(overflowMessages(capture), isEmpty);

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TaskTrashScreen)),
      );

      // Task information remains readable and action buttons stay visible.
      expect(
        find.textContaining('A very long task title'),
        findsOneWidget,
      );
      expect(find.textContaining('Operations'), findsOneWidget);
      // The overdue due-date row is actually rendered (it used to overflow
      // the card before the row became a Wrap).
      expect(find.textContaining(l10n.overdue), findsOneWidget);
      expect(find.byTooltip(l10n.restoreTooltip), findsOneWidget);
      expect(find.byTooltip(l10n.forceArchiveTooltip), findsOneWidget);
    });

    testWidgets('no right overflow at a wider width', (tester) async {
      final capture = _OverflowCapture()..start();
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(capture.stop);

      final repository = _TrashTaskRepository(
        tasks: [
          _longTask(
            id: 1,
            title: 'A very long task title that needs to wrap on narrow screens',
            responsibleName: 'A Very Long Responsible Person Name',
            departmentName: 'Operations',
          ),
        ],
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          locale: const Locale('en'),
          home: TaskTrashScreen(
            user: _admin,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      debugPrint('EN wide trash overflow messages: ${overflowMessages(capture)}');

      expect(overflowMessages(capture), isEmpty);
      expect(find.textContaining('A very long task title'), findsOneWidget);
    });
  });

  group('deleted tasks card overflow (Arabic RTL)', () {
    testWidgets('no overflow and unchanged at 360dp RTL', (tester) async {
      final capture = _OverflowCapture()..start();
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(capture.stop);

      final repository = _TrashTaskRepository(
        tasks: [
          _longTask(
            id: 1,
            title: 'عنوان مهمة طويل جداً يحتاج إلى تغليف على الشاشات الضيقة',
            responsibleName: 'شخص مسؤول جداً له اسم طويل جداً',
            departmentName: 'العمليات',
          ),
        ],
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          locale: const Locale('ar'),
          home: TaskTrashScreen(
            user: _admin,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      debugPrint('AR trash overflow messages: ${overflowMessages(capture)}');

      // No RenderFlex overflow on the narrow Arabic screen.
      expect(overflowMessages(capture), isEmpty);

      // Arabic task information remains visible and unchanged.
      expect(
        find.textContaining('عنوان مهمة طويل جداً'),
        findsOneWidget,
      );

      final l10n = AppLocalizations.of(
        tester.element(find.byType(TaskTrashScreen)),
      );
      expect(find.byTooltip(l10n.restoreTooltip), findsOneWidget);
      expect(find.byTooltip(l10n.forceArchiveTooltip), findsOneWidget);
    });
  });
}

final _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

ManagedTask _longTask({
  required int id,
  required String title,
  required String responsibleName,
  required String departmentName,
}) {
  return ManagedTask(
    id: id,
    title: title,
    description: 'Deleted task description.',
    // A pending task with a past due date renders the overdue due-date row,
    // which is the row that used to overflow the card in English LTR.
    status: TaskStatus.pending,
    priority: TaskPriority.high,
    createdBy: 1,
    departmentId: 7,
    department: TaskDepartment(id: 7, name: departmentName),
    creator: const TaskPerson(id: 1, name: 'Amina Admin'),
    dueDate: DateTime(2026, 1, 1),
    assignments: [
      TaskAssignment(
        id: 13,
        userId: 13,
        isResponsible: true,
        user: TaskPerson(id: 13, name: responsibleName),
      ),
    ],
  );
}

class _TrashTaskRepository implements TaskManagementRepository {
  _TrashTaskRepository({this.tasks = const []});

  final List<ManagedTask> tasks;

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => tasks;

  @override
  Future<TaskPage> getTasks({
    int page = 1,
    int perPage = 15,
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
    int? assignedTo,
    bool? overdue,
    String? sortBy,
    String? sortDirection,
  }) => throw UnimplementedError();

  @override
  Future<ManagedTask> getTask(int id) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getUpcomingTasks() => throw UnimplementedError();

  @override
  Future<List<TaskComment>> getComments(int taskId) => throw UnimplementedError();

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) => throw UnimplementedError();

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) => throw UnimplementedError();

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) => throw UnimplementedError();

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) => throw UnimplementedError();

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) => throw UnimplementedError();

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) => throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) => throw UnimplementedError();
}
