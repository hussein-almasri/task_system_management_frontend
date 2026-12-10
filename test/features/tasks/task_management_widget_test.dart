import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_assignment_sheet.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_details_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_form_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_list_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

void main() {
  testWidgets('task list shows errors with retry and loads tasks', (
    tester,
  ) async {
    final repository = _TaskRepository(tasks: [_pendingTask], failures: 1);
    await tester.pumpWidget(
      MaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Task service unavailable.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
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
      MaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create task'), findsNothing);
    expect(find.text('Prepare release'), findsOneWidget);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'quarterly');
    await tester.pumpAndSettle();
    expect(find.text('Prepare release'), findsNothing);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Create task'), findsOneWidget);
  });

  testWidgets('task form rejects missing required fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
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
      MaterialApp(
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

  testWidgets('assignment picker requires and sends one responsible assignee', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      MaterialApp(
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
      MaterialApp(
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
  _TaskRepository({this.tasks = const [], ManagedTask? task, this.failures = 0})
    : task = task ?? (tasks.isEmpty ? _pendingTask : tasks.first);

  final List<ManagedTask> tasks;
  final ManagedTask task;
  final int failures;
  int _loadCalls = 0;
  TaskStatus? updatedStatus;
  List<int>? assignedUserIds;
  int? responsibleUserId;

  @override
  Future<List<ManagedTask>> getTasks() async {
    if (_loadCalls++ < failures) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }
    return tasks;
  }

  @override
  Future<ManagedTask> getTask(int id) async =>
      updatedStatus == null ? task : _withStatus(task, updatedStatus!);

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
  }) async => task;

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
