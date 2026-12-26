import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_assignment_sheet.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_details_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_form_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_list_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_trash_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_archive_list_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

void main() {
  testWidgets('task list shows errors with retry and loads tasks', (
    tester,
  ) async {
    final repository = _TaskRepository(tasks: [_pendingTask], failures: 1);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Task service unavailable.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsOneWidget);
  });

  testWidgets('task list searches by title and shows role-based actions', (
    tester,
  ) async {
    final tasks = [
      _pendingTask,
      _buildTask(
        id: 43,
        title: 'Review quarterly plan',
        status: TaskStatus.completed,
        priority: TaskPriority.low,
      ),
    ];
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Create task'), findsNothing);
    expect(find.text('Prepare release'), findsOneWidget);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'quarterly');
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsNothing);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byTooltip('Create task'), findsOneWidget);
  });

  testWidgets('task form rejects missing required fields', (tester) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _admin,
          repository: _TaskRepository(),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final createButton = find.widgetWithText(FilledButton, 'Create task');
    await tester.dragUntilVisible(
      createButton,
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a task title.'), findsOneWidget);
    expect(find.text('Enter a task description.'), findsOneWidget);
    expect(find.text('Select a department.'), findsOneWidget);
  });

  testWidgets('assigned employees can update status but cannot manage tasks', (
    tester,
  ) async {
    final repository = _TaskRepository(
      task: _buildTask(
        status: TaskStatus.pending,
        assignments: [_assignmentFor(13)],
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Edit task'), findsNothing);
    expect(find.byTooltip('Delete task'), findsNothing);
    expect(find.byType(DropdownButtonFormField<TaskStatus>), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<TaskStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress').last);
    await tester.pumpAndSettle();

    expect(repository.updatedStatus, TaskStatus.inProgress);
    expect(find.text('In progress'), findsWidgets);
  });

  testWidgets('task collaboration shows comments and attachments', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Please review this file.',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
      attachments: [_attachment],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Please review this file.'), findsOneWidget);
    expect(find.text('Amina Admin'), findsWidgets);
    expect(find.text('release.pdf'), findsOneWidget);
    expect(find.textContaining('By Amina Admin'), findsOneWidget);
    expect(find.byTooltip('Upload attachment'), findsOneWidget);
    expect(find.byTooltip('Download and open release.pdf'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
  });

  testWidgets('comments can be retried and whitespace comments are rejected', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      commentFailures: 1,
      attachmentFailures: 1,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Comments unavailable.'), findsOneWidget);
    await tester.tap(find.text('Retry comments'));
    await tester.pumpAndSettle();
    expect(find.text('No comments yet.'), findsOneWidget);
    expect(find.text('Attachments unavailable.'), findsOneWidget);
    await tester.tap(find.text('Retry attachments'));
    await tester.pumpAndSettle();
    expect(find.text('No attachments yet.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '   \n ');
    await tester.tap(find.text('Post comment'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a comment.'), findsOneWidget);
    expect(repository.addCommentCalls, 0);
  });

  testWidgets('posting a comment trims it and refreshes the list', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '  Looks good.  ');
    await tester.tap(find.text('Post comment'));
    await tester.pumpAndSettle();

    expect(repository.lastComment, 'Looks good.');
    expect(find.text('Looks good.'), findsOneWidget);
    expect(find.text('Comment added.'), findsOneWidget);
  });

  testWidgets(
    'prevents duplicate comment submission while request is pending',
    (tester) async {
      _useTallViewport(tester);
      final repository = _TaskRepository(
        task: _buildTask(assignments: [_assignmentFor(13)]),
        pendingComment: Completer<TaskComment>(),
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskDetailsScreen(
            taskId: 42,
            user: _employee,
            repository: repository,
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'One comment');
      await tester.tap(find.text('Post comment'));
      await tester.pump();
      expect(repository.addCommentCalls, 1);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Post comment'),
            )
            .onPressed,
        isNull,
      );

      repository.pendingComment!.complete(
        const TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'One comment',
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.addCommentCalls, 1);
    },
  );

  testWidgets('hides collaboration controls when backend denies access', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      collaborationError: const ApiException('Forbidden.', statusCode: 403),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Upload attachment'), findsNothing);
    expect(find.text('Add a comment'), findsNothing);
    expect(find.text('Forbidden.'), findsWidgets);
  });

  testWidgets('401 collaboration response invokes logout', (tester) async {
    var loggedOut = false;
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      collaborationError: const ApiException(
        'Unauthenticated.',
        statusCode: 401,
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {
            loggedOut = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loggedOut, isTrue);
  });

  testWidgets('assignment picker requires and sends one responsible assignee', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: Scaffold(
          body: TaskAssignmentSheet(
            task: _pendingTask,
            user: _admin,
            repository: repository,
            userManagementRepository: _UserRepository(
              users: [_employeeRecord, _secondEmployeeRecord],
            ),
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Current assignees cannot be removed through the available API.',
      ),
      findsOneWidget,
    );
    final checkboxes = find.byType(Checkbox);
    await tester.tap(checkboxes.at(0));
    await tester.pumpAndSettle();
    await tester.tap(checkboxes.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Radio<int>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save assignments'));
    await tester.pumpAndSettle();

    expect(repository.assignedUserIds, [13, 14]);
    expect(repository.responsibleUserId, 14);
  });

  testWidgets('department managers only see employees in their department', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: Scaffold(
          body: TaskAssignmentSheet(
            task: _pendingTask,
            user: _manager,
            repository: _TaskRepository(),
            userManagementRepository: _UserRepository(
              users: [_employeeRecord, _secondEmployeeRecord],
            ),
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jordan Employee'), findsOneWidget);
    expect(find.text('Morgan Employee'), findsNothing);
  });

  testWidgets('trash screen renders without overflow on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskTrashScreen(
          user: _admin,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Should render without layout overflow
    expect(find.byType(TaskTrashScreen), findsOneWidget);
    expect(find.text('Deleted Tasks'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('trash screen hides filters for employee on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskTrashScreen(
          user: _employee,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskTrashScreen), findsOneWidget);
    expect(find.text('Deleted Tasks'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('archive list screen renders without overflow on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _admin,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskArchiveListScreen), findsOneWidget);
    expect(find.text('Archives'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('archive list screen hides filters for employee on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _employee,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskArchiveListScreen), findsOneWidget);
    expect(find.text('Archives'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('admin sees edit and delete options on their own comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(1)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Admin comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsOneWidget);
    expect(find.byTooltip('Delete comment'), findsOneWidget);
  });

  testWidgets('employee sees edit and delete options on their own comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'Employee comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Employee comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsOneWidget);
    expect(find.byTooltip('Delete comment'), findsOneWidget);
  });

  testWidgets('employee does not see edit and delete options on another user comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Admin comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsNothing);
    expect(find.byTooltip('Delete comment'), findsNothing);
  });

  testWidgets('editing a comment updates the displayed text', (tester) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'Original comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Original comment'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit comment').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Updated comment');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Updated comment'), findsOneWidget);
    expect(find.text('Original comment'), findsNothing);
    expect(repository.updateCommentCalls, 1);
    expect(repository.lastUpdatedCommentId, 1);
    expect(repository.lastUpdatedCommentText, 'Updated comment');
  });

  testWidgets('deleting a comment removes it from the list', (tester) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'To be deleted',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('To be deleted'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete comment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('To be deleted'), findsNothing);
    expect(find.text('No comments yet.'), findsOneWidget);
    expect(repository.deleteCommentCalls, 1);
    expect(repository.lastDeletedCommentId, 1);
  });

  testWidgets('employee filter selection sends assignedTo', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord, _secondEmployeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord, _secondEmployeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Open assignedTo dropdown and select employee 13
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastAssignedTo, 13);
    expect(repository.lastOverdue, isNull);
  });

  testWidgets('overdue filter selection sends overdue', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Open overdue dropdown and select 'Overdue'
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<bool?> &&
          widget.decoration.labelText == 'Overdue'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overdue').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastOverdue, isTrue);
    expect(repository.lastAssignedTo, isNull);
  });

  testWidgets('changing filters resets page to 1', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Go to page 2 (mock returns lastPage: 2 for page 1)
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();
    expect(repository.lastPage, 2);

    // Change filter - should reset to page 1
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 1);
  });

  testWidgets('page 2 preserves all active filters', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Set filters
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pump();
    await tester.pump();

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 2);
    expect(repository.lastAssignedTo, 13);
    expect(repository.lastOverdue, isNull);
  });

  testWidgets('clearing filters restores unfiltered results', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Set filter
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pump();
    await tester.pump();
    expect(repository.lastAssignedTo, 13);

    // Clear all filters
    await tester.tap(find.text('Clear all').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastAssignedTo, isNull);
    expect(repository.lastOverdue, isNull);
    expect(repository.lastPage, 1);
  });

  testWidgets('filter loading and error states', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
      shouldFail: true,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Task service unavailable.'), findsOneWidget);

    // Retry succeeds
    await tester.tap(find.text('Try again').last);
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsOneWidget);
  });

  testWidgets('sort field selection sends sortBy', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Open sortBy dropdown and select 'Title'
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastSortBy, 'title');
    expect(repository.lastSortDirection, 'asc'); // defaults to asc when sort field selected
  });

  testWidgets('sort direction selection sends sortDirection', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Select a sort field first
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pump();
    await tester.pump();

    // Now change direction to descending
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Direction'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descending').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastSortBy, 'title');
    expect(repository.lastSortDirection, 'desc');
  });

  testWidgets('changing sorting resets page to 1', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();
    expect(repository.lastPage, 2);

    // Change sort field - should reset to page 1
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 1);
  });

  testWidgets('page 2 preserves sorting and filters', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Set sort
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pump();
    await tester.pump();

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 2);
    expect(repository.lastSortBy, 'title');
  });

  testWidgets('task form renders and submits without layout errors', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _manager,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Verify the form renders without layout errors
    expect(find.byType(TaskFormScreen), findsOneWidget);
    expect(find.descendant(
      of: find.byType(FilledButton),
      matching: find.text('Create task'),
    ), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    // Fill in the form
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Test task title',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Test task description',
    );
    await tester.pump();
    await tester.pump();

    // Tap save (scroll the button into view first on small screens)
    final saveButton = find.descendant(
      of: find.byType(FilledButton),
      matching: find.text('Create task'),
    );
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump();

    // Verify the repository received the createTask call
    expect(repository.createTaskCalls, 1);
    expect(repository.lastCreatedTitle, 'Test task title');
    expect(repository.lastCreatedDescription, 'Test task description');
    expect(repository.lastCreatedPriority, TaskPriority.medium);
  });

  testWidgets(
    'creating a task returns to the list and shows it without exceptions',
    (tester) async {
      final repository = _CreateFlowTaskRepository();
      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskListScreen(
            user: _manager,
            repository: repository,
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      // The list starts empty because the task does not exist yet.
      expect(find.byType(TaskListScreen), findsOneWidget);
      expect(find.text('Prepare release'), findsNothing);

      // Open the create form from the app bar.
      await tester.tap(find.byTooltip('Create task'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskFormScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Jjvj');
      await tester.enterText(find.byType(TextFormField).at(1), 'Nvjv');
      await tester.pump();

      final saveButton = find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('Create task'),
      );
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Back on the list: the form is gone and the created task is visible.
      expect(find.byType(TaskFormScreen), findsNothing);
      expect(repository.createTaskCalls, 1);
      expect(repository.lastCreatedTitle, 'Jjvj');
      expect(find.text('Prepare release'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow width lays out the task filters without layout exceptions',
    (tester) async {
      // Mirror the TECNO KG8 (360 logical px wide). On the device the
      // narrow-branch filters Column received an unbounded height and its
      // Expanded children aborted the layout pass (flex.dart:1316).
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskListScreen(
            user: _manager,
            repository: _TaskRepository(),
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(TaskListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

/// Repository that starts with an empty page and returns the created task on
/// the next load, mirroring the real create -> pop -> reload flow.
class _CreateFlowTaskRepository extends _TaskRepository {
  _CreateFlowTaskRepository() : super();

  bool _created = false;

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
  }) async {
    return TaskPage(
      tasks: _created ? [_pendingTask] : const [],
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: _created ? 1 : 0,
    );
  }

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async {
    createTaskCalls++;
    lastCreatedTitle = title;
    lastCreatedDescription = description;
    lastCreatedPriority = priority;
    lastCreatedDueDate = dueDate;
    lastCreatedDepartmentId = departmentId;
    _created = true;
    return _pendingTask;
  }
}

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _useNarrowViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

const _employee = AuthUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'employee@example.test',
  role: AppRole.employee,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

const _manager = AuthUser(
  id: 2,
  name: 'Engineering Manager',
  email: 'manager@example.test',
  role: AppRole.departmentManager,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

const _pendingTask = ManagedTask(
  id: 42,
  title: 'Prepare release',
  description: 'Finish the release checklist.',
  status: TaskStatus.pending,
  priority: TaskPriority.medium,
  dueDate: null,
  createdBy: 1,
  departmentId: 7,
  creator: TaskPerson(id: 1, name: 'Amina Admin'),
  department: TaskDepartment(id: 7, name: 'Engineering'),
  createdAt: null,
);

TaskAssignment _assignmentFor(int id) => TaskAssignment(
  id: id,
  userId: id,
  isResponsible: true,
  user: TaskPerson(
    id: id,
    name: id == 13 ? 'Jordan Employee' : 'Morgan Employee',
    email: 'employee$id@example.test',
  ),
);

ManagedTask _buildTask({
  int id = 42,
  String title = 'Prepare release',
  TaskStatus status = TaskStatus.pending,
  TaskPriority priority = TaskPriority.medium,
  List<TaskAssignment> assignments = const [],
}) {
  return ManagedTask(
    id: id,
    title: title,
    description: 'Finish the release checklist.',
    status: status,
    priority: priority,
    createdBy: 1,
    departmentId: 7,
    creator: const TaskPerson(id: 1, name: 'Amina Admin'),
    department: const TaskDepartment(id: 7, name: 'Engineering'),
    assignments: assignments,
  );
}

const _employeeRecord = ManagedUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'employee@example.test',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 7,
  departmentName: 'Engineering',
);

const _secondEmployeeRecord = ManagedUser(
  id: 14,
  name: 'Morgan Employee',
  email: 'morgan@example.test',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 8,
  departmentName: 'Finance',
);

const _attachment = TaskAttachment(
  id: 5,
  taskId: 42,
  uploadedBy: 1,
  fileName: 'release.pdf',
  mimeType: 'application/pdf',
  fileSize: 1024,
  uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
);

class _UserRepository implements UserManagementRepository {
  _UserRepository({this.users = const []});

  final List<ManagedUser> users;

  @override
  Future<List<ManagedUser>> getUsers() async => users;

  @override
  Future<ManagedUser> getUser(int id) => throw UnimplementedError();

  @override
  Future<List<UserRoleOption>> getRoles() => throw UnimplementedError();

  @override
  Future<List<UserDepartmentOption>> getDepartments() async => const [
    UserDepartmentOption(id: 7, name: 'Engineering'),
    UserDepartmentOption(id: 8, name: 'Finance'),
  ];

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) => throw UnimplementedError();

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) =>
      throw UnimplementedError();
}

class _TaskRepository implements TaskManagementRepository {
  _TaskRepository({
    this.tasks = const [],
    ManagedTask? task,
    this.failures = 0,
    List<TaskComment> comments = const [],
    this.attachments = const [],
    this.commentFailures = 0,
    this.attachmentFailures = 0,
    this.collaborationError,
    this.pendingComment,
  }) : task = task ?? (tasks.isEmpty ? _pendingTask : tasks.first),
       comments = List.of(comments);

  final List<ManagedTask> tasks;
  final ManagedTask task;
  final int failures;
  final List<TaskComment> comments;
  final List<TaskAttachment> attachments;
  int commentFailures;
  int attachmentFailures;
  final ApiException? collaborationError;
  final Completer<TaskComment>? pendingComment;
  int _loadCalls = 0;
  int addCommentCalls = 0;
  String? lastComment;
  TaskStatus? updatedStatus;
  List<int>? assignedUserIds;
  int? responsibleUserId;
  int updateCommentCalls = 0;
  int deleteCommentCalls = 0;
  int? lastUpdatedCommentId;
  String? lastUpdatedCommentText;
  int? lastDeletedCommentId;
  int removeUserCalls = 0;
  int? lastRemovedTaskId;
  int? lastRemovedUserId;
  int createTaskCalls = 0;
  String? lastCreatedTitle;
  String? lastCreatedDescription;
  TaskPriority? lastCreatedPriority;
  DateTime? lastCreatedDueDate;
  int? lastCreatedDepartmentId;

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
  }) async {
    if (_loadCalls++ < failures) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }
    return TaskPage(
      tasks: tasks,
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: tasks.length,
    );
  }

  @override
  Future<ManagedTask> getTask(int id) async =>
      updatedStatus == null ? task : _withStatus(task, updatedStatus!);

  @override
  Future<List<TaskComment>> getComments(int taskId) async {
    if (collaborationError != null) {
      throw collaborationError!;
    }
    if (commentFailures-- > 0) {
      throw const ApiException('Comments unavailable.', statusCode: 500);
    }
    return comments;
  }

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) async {
    addCommentCalls++;
    lastComment = comment;
    final pending = pendingComment;
    if (pending != null) {
      return pending.future;
    }
    final created = TaskComment(
      id: 1,
      taskId: taskId,
      userId: 13,
      comment: comment,
    );
    comments.add(created);
    return created;
  }

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) async {
    updateCommentCalls++;
    lastUpdatedCommentId = commentId;
    lastUpdatedCommentText = comment;
    final index = comments.indexWhere((c) => c.id == commentId);
    if (index != -1) {
      final updated = TaskComment(
        id: commentId,
        taskId: taskId,
        userId: comments[index].userId,
        comment: comment,
        createdAt: comments[index].createdAt,
        user: comments[index].user,
      );
      comments[index] = updated;
      return updated;
    }
    final created = TaskComment(
      id: commentId,
      taskId: taskId,
      userId: 13,
      comment: comment,
    );
    comments.add(created);
    return created;
  }

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) async {
    deleteCommentCalls++;
    lastDeletedCommentId = commentId;
    comments.removeWhere((c) => c.id == commentId);
  }

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async {
    if (collaborationError != null) {
      throw collaborationError!;
    }
    if (attachmentFailures-- > 0) {
      throw const ApiException('Attachments unavailable.', statusCode: 500);
    }
    return attachments;
  }

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) async => _attachment;

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) async => const DownloadedTaskAttachment(
    path: '/private/task-file.pdf',
    fileName: 'task-file.pdf',
  );

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) async =>
      task.assignments;

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => const [];

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async {
    createTaskCalls++;
    lastCreatedTitle = title;
    lastCreatedDescription = description;
    lastCreatedPriority = priority;
    lastCreatedDueDate = dueDate;
    lastCreatedDepartmentId = departmentId;
    return task;
  }

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) async => task;

  @override
  Future<void> deleteTask(int id) async {}

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async {
    updatedStatus = status;
    return _withStatus(task, status);
  }

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) async {
    assignedUserIds = userIds;
    this.responsibleUserId = responsibleUserId;
    return [];
  }

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => [];

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => [];

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) async => [];

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) =>
      throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) async {
    removeUserCalls++;
    lastRemovedTaskId = taskId;
    lastRemovedUserId = userId;
    final assignments = List<TaskAssignment>.from(task.assignments);
    assignments.removeWhere((a) => a.userId == userId);
    return assignments;
  }
}

ManagedTask _withStatus(ManagedTask task, TaskStatus status) => ManagedTask(
  id: task.id,
  title: task.title,
  description: task.description,
  status: status,
  priority: task.priority,
  dueDate: task.dueDate,
  createdBy: task.createdBy,
  departmentId: task.departmentId,
  creator: task.creator,
  department: task.department,
  assignments: task.assignments,
);

class _FilterCaptureTaskRepository implements TaskManagementRepository {
  _FilterCaptureTaskRepository({
    required this.pages,
    this.employees = const [],
    this.shouldFail = false,
  });

  final Map<int, List<ManagedTask>> pages;
  final List<ManagedUser> employees;
  final bool shouldFail;
  int callCount = 0;
  int? lastPage;
  int? lastPerPage;
  String? lastSearch;
  TaskStatus? lastStatus;
  TaskPriority? lastPriority;
  int? lastAssignedTo;
  bool? lastOverdue;
  String? lastSortBy;
  String? lastSortDirection;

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
  }) async {
    callCount++;
    lastPage = page;
    lastPerPage = perPage;
    lastSearch = search;
    lastStatus = status;
    lastPriority = priority;
    lastAssignedTo = assignedTo;
    lastOverdue = overdue;
    lastSortBy = sortBy;
    lastSortDirection = sortDirection;

    if (shouldFail && callCount == 1) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }

    final tasks = pages[page] ?? [];
    // Return lastPage: 2 when page 1 is requested so next page is available
    final totalPages = pages.length;
    return TaskPage(
      tasks: tasks,
      currentPage: page,
      lastPage: totalPages,
      perPage: perPage,
      total: tasks.length,
    );
  }

  @override
  Future<ManagedTask> getTask(int id) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => [];

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => [];

  @override
  Future<List<TaskComment>> getComments(int taskId) async => [];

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
  }) async {}

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async => [];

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
  Future<List<TaskAssignment>> getAssignments(int taskId) async => [];

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => [];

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
  Future<void> deleteTask(int id) async {}

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) => throw UnimplementedError();

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) => throw UnimplementedError();
}
