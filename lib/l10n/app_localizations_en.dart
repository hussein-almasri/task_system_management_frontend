// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Task Management System';

  @override
  String get overview => 'Overview';

  @override
  String get tasks => 'Tasks';

  @override
  String get myTasks => 'My Tasks';

  @override
  String get reports => 'Reports';

  @override
  String get notifications => 'Notifications';

  @override
  String get more => 'More';

  @override
  String get profile => 'Profile';

  @override
  String get signOut => 'Sign out';

  @override
  String get userManagement => 'User Management';

  @override
  String get departmentManagement => 'Department Management';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get role => 'Role';

  @override
  String get department => 'Department';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading…';

  @override
  String get unknownError => 'Something went wrong. Please try again.';

  @override
  String get pending => 'Pending';

  @override
  String get inProgress => 'In progress';

  @override
  String get onHold => 'On hold';

  @override
  String get completed => 'Completed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get low => 'Low';

  @override
  String get medium => 'Medium';

  @override
  String get high => 'High';

  @override
  String get urgent => 'Urgent';

  @override
  String get admin => 'Administrator';

  @override
  String get departmentManager => 'Department manager';

  @override
  String get employee => 'Employee';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String dueInDays(Object count) {
    return 'Due in $count days';
  }

  @override
  String dueOn(Object date) {
    return 'Due $date';
  }

  @override
  String createdOn(Object date) {
    return 'Created $date';
  }

  @override
  String welcomeUser(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get selectLanguage => 'Choose language';

  @override
  String get languageChanged => 'Language updated';

  @override
  String get sessionLoading => 'Restoring your session…';

  @override
  String get noTasks => 'No tasks found';

  @override
  String get noNotifications => 'You are all caught up';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get clear => 'Clear';

  @override
  String get allStatuses => 'All statuses';

  @override
  String get allPriorities => 'All priorities';

  @override
  String get allDepartments => 'All departments';

  @override
  String get allEmployees => 'All employees';

  @override
  String get allRoles => 'All roles';

  @override
  String get allStatusesUsers => 'All account statuses';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get statusLabel => 'Status';

  @override
  String get priorityLabel => 'Priority';

  @override
  String statusFilter(Object status) {
    return 'Status: $status';
  }

  @override
  String priorityFilter(Object priority) {
    return 'Priority: $priority';
  }

  @override
  String prioritySuffix(Object priority) {
    return '$priority priority';
  }

  @override
  String get clearAll => 'Clear all';

  @override
  String get noDepartment => 'No department';

  @override
  String get departmentNotAssigned => 'Department not assigned';

  @override
  String get responsible => 'Responsible';

  @override
  String get dueDate => 'Due date';

  @override
  String unknownUser(Object id) {
    return 'User $id';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get createTask => 'Create task';

  @override
  String get editTask => 'Edit task';

  @override
  String get deleteTask => 'Delete task';

  @override
  String get createUser => 'Create user';

  @override
  String get editUser => 'Edit user';

  @override
  String get createDepartment => 'Create department';

  @override
  String get editDepartment => 'Edit department';

  @override
  String get taskTitle => 'Title';

  @override
  String get description => 'Description';

  @override
  String get searchTasks => 'Search tasks by title';

  @override
  String get searchUsers => 'Search by name or email';

  @override
  String get createTaskTooltip => 'Create task';

  @override
  String get refreshTasks => 'Refresh tasks';

  @override
  String get clearSearch => 'Clear search';

  @override
  String overdueTasks(Object count) {
    return '$count overdue';
  }

  @override
  String get viewAllTasks => 'View all tasks';

  @override
  String get totalTasks => 'Total tasks';

  @override
  String get departmentTasks => 'Department tasks';

  @override
  String get overdueLabel => 'Overdue';

  @override
  String get completedLabel => 'Completed';

  @override
  String get pendingLabel => 'Pending';

  @override
  String get inProgressLabel => 'In progress';

  @override
  String get openTasks => 'Open tasks';

  @override
  String get reportsAnalytics => 'Reports & Analytics';

  @override
  String get departmentDetails => 'Department details';

  @override
  String get userDetails => 'User details';

  @override
  String get taskDetails => 'Task details';

  @override
  String get departmentCreated => 'Department created successfully.';

  @override
  String get departmentUpdated => 'Department updated successfully.';

  @override
  String get userCreated => 'User created successfully.';

  @override
  String get userUpdated => 'User updated successfully.';

  @override
  String get commentAdded => 'Comment added.';

  @override
  String get attachmentUploaded => 'Attachment uploaded.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteTaskConfirm => 'Delete task?';

  @override
  String get deleteTaskDescription => 'This task will be permanently deleted.';

  @override
  String get noTaskFound => 'Task not found.';

  @override
  String get noUserFound => 'User not found.';

  @override
  String get noDepartmentFound => 'Department not found.';

  @override
  String get noComments => 'No comments yet.';

  @override
  String get noAttachments => 'No attachments yet.';

  @override
  String get noTaskHistory => 'No task history is available.';

  @override
  String get noAssignments => 'No users are assigned yet.';

  @override
  String get manage => 'Manage';

  @override
  String get postComment => 'Post comment';

  @override
  String get editComment => 'Edit comment';

  @override
  String get editCommentTooltip => 'Edit comment';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get deleteCommentTooltip => 'Delete comment';

  @override
  String get deleteCommentConfirm =>
      'Are you sure you want to delete this comment?';

  @override
  String get commentUpdated => 'Comment updated.';

  @override
  String get commentDeleted => 'Comment deleted.';

  @override
  String get enterComment => 'Enter a comment.';

  @override
  String get commentText => 'Comment';

  @override
  String get delete => 'Delete';

  @override
  String get attachments => 'Attachments';

  @override
  String get history => 'History';

  @override
  String get createAssignment => 'Save assignments';

  @override
  String get tryAgain => 'Try again';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get signOutTooltip => 'Sign out';

  @override
  String chooseDate(Object label) {
    return 'Choose $label';
  }

  @override
  String clearDate(Object label) {
    return 'Clear $label';
  }

  @override
  String get selectDepartment => 'Select a department';

  @override
  String get departmentLabel => 'Department';

  @override
  String get employeeLabel => 'Employee';

  @override
  String get trendInterval => 'Trend interval';

  @override
  String get searchDepartments => 'Search departments by name';

  @override
  String get permissionTaskManage =>
      'You do not have permission to manage tasks.';

  @override
  String get permissionUserManage =>
      'You do not have permission to manage users.';

  @override
  String get permissionDepartmentManage =>
      'You do not have permission to manage departments.';

  @override
  String get permissionDepartmentView =>
      'You do not have permission to view this department.';

  @override
  String get permissionUserView =>
      'You do not have permission to view this user.';

  @override
  String get noActiveEmployees =>
      'No active employees are available to assign.';

  @override
  String get searchTaskEmpty => 'No tasks match your filters.';

  @override
  String get loadingTasks => 'Loading tasks…';

  @override
  String get loadingUsers => 'Loading users…';

  @override
  String get loadingDepartments => 'Loading departments…';

  @override
  String get loginTitle => 'Sign in to your account';

  @override
  String get emailAddress => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get noDepartmentsConfigured => 'No departments are configured yet.';

  @override
  String get loadingDepartmentSummary => 'Loading department summary...';

  @override
  String get reportsUnavailable => 'Reports are unavailable right now.';

  @override
  String get emptyNotifications => 'You are all caught up';

  @override
  String get unreadNotifications => 'Unread notifications';

  @override
  String get markRead => 'Mark as read';

  @override
  String get refresh => 'Refresh';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get allRolesLabel => 'All roles';

  @override
  String get allStatusesLabel => 'All statuses';

  @override
  String get departmentSearchHint => 'Search departments';

  @override
  String get userSearchHint => 'Search users';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get taskInformation => 'Task information';

  @override
  String get schedulingDepartment => 'Scheduling and department';

  @override
  String get accountDetails => 'Account details';

  @override
  String get accessDepartment => 'Access and department';

  @override
  String get departmentInformation => 'Department information';

  @override
  String get activeEmployeesTip =>
      'Select one or more employees, then choose one responsible lead';

  @override
  String get assigneeRemovalNote =>
      'Existing assignees cannot be removed here.';

  @override
  String get comments => 'Comments';

  @override
  String get noNotificationsYet => 'No notifications yet.';

  @override
  String updatedAt(Object date) {
    return 'Updated $date';
  }

  @override
  String departmentCount(Object count) {
    return '$count departments';
  }

  @override
  String employeeCount(Object count) {
    return '$count employees';
  }

  @override
  String taskCount(Object count) {
    return '$count tasks';
  }

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Sign in with your organization account to continue.';

  @override
  String get organizationAccessNote =>
      'Your access and workspace are managed by your organization.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get brandSlogan => 'Plan clearly. Work together.';

  @override
  String get search => 'Search';

  @override
  String get creatorUnavailable => 'Creator unavailable';

  @override
  String get addTask => 'Add a task';

  @override
  String get updateTaskInfo => 'Update task information';

  @override
  String get sectionTaskSubtitle => 'Add a clear title and description.';

  @override
  String get sectionScheduleSubtitle =>
      'Set priority, due date, and department.';

  @override
  String get noDueDate => 'No due date';

  @override
  String get chooseDueDate => 'Choose due date';

  @override
  String get clearDueDate => 'Clear due date';

  @override
  String get yourDepartmentUnavailable => 'Your department is unavailable.';

  @override
  String enterTaskField(Object field) {
    return 'Enter a task $field.';
  }

  @override
  String get titleTooLong => 'Task title must be 255 characters or fewer.';

  @override
  String get selectDepartmentError => 'Select a department.';

  @override
  String get companyOverview => 'Company-wide overview';

  @override
  String get departmentTaskStatus => 'Department task status';

  @override
  String get departmentTaskPriority => 'Department task priority';

  @override
  String get departments => 'Departments';

  @override
  String get companyTaskTotals =>
      'Task totals and completion across the company';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get manageUsers => 'Manage users';

  @override
  String get manageDepartments => 'Manage departments';

  @override
  String get departmentTasksAction => 'Department tasks';

  @override
  String get teamAssignments => 'Team assignments';

  @override
  String get teamAssignmentsDescription =>
      'Current assigned tasks and responsible counts. These are assignment totals, not productivity measures.';

  @override
  String get myTasksHeader => 'My tasks';

  @override
  String get myTasksDescription => 'A quick look at tasks assigned to you';

  @override
  String get openMyTasks => 'Open my tasks';

  @override
  String get tasksLabel => 'Tasks';

  @override
  String get completion => 'Completion';

  @override
  String get noDepartmentStatistics =>
      'No department statistics for the selected filters.';

  @override
  String get departmentStatisticsDescription =>
      'Department totals will appear when report data is available.';

  @override
  String get noTeamAssignments => 'No team assignments to show';

  @override
  String get teamAssignmentsEmptyDescription =>
      'Employee assignment totals will appear when report data is available.';

  @override
  String get assignedTasks => 'Assigned tasks';

  @override
  String assignedCount(Object count) {
    return '$count assigned';
  }

  @override
  String responsibleCount(Object count) {
    return '$count responsible';
  }

  @override
  String pendingCount(Object count) {
    return '$count pending';
  }

  @override
  String inProgressCount(Object count) {
    return '$count in progress';
  }

  @override
  String get noAssignedTasks => 'No assigned tasks yet';

  @override
  String get assignedTasksAppear => 'Tasks assigned to you will appear here.';

  @override
  String dueTodayWithDate(Object date) {
    return 'Due today · $date';
  }

  @override
  String dueTomorrowWithDate(Object date) {
    return 'Due tomorrow · $date';
  }

  @override
  String overdueWithDate(Object date) {
    return 'Overdue · $date';
  }

  @override
  String dueInDaysWithDate(Object count, Object date) {
    return 'Due in $count days · $date';
  }

  @override
  String dueDateWithDate(Object date) {
    return 'Due $date';
  }

  @override
  String get viewReports => 'View reports';

  @override
  String get assigned => 'Assigned';

  @override
  String get responsibleCountLabel => 'Responsible';

  @override
  String get unavailableData => 'Dashboard data could not be loaded.';

  @override
  String get loadingOverview => 'Loading your overview…';

  @override
  String unreadCount(Object count) {
    return '$count unread';
  }

  @override
  String get dateUnavailable => 'Date unavailable';

  @override
  String get newNotificationsAppear => 'New notifications will appear here.';

  @override
  String get notificationsUnavailable => 'Notifications could not be loaded.';

  @override
  String get created => 'Created';

  @override
  String get notSet => 'Not set';

  @override
  String get taskCreatedAction => 'Task created';

  @override
  String get taskUpdatedAction => 'Task updated';

  @override
  String get statusChangedAction => 'Status changed';

  @override
  String get taskAssignedAction => 'Task assigned';

  @override
  String get commentAddedAction => 'Comment added';

  @override
  String get attachmentAddedAction => 'Attachment added';

  @override
  String get assigneeScopeAnyDepartment =>
      'Choose active employees from any department.';

  @override
  String get assigneeScopeDepartment =>
      'Choose active employees in your department.';

  @override
  String get assignmentTip =>
      'Select one or more employees, then choose one responsible lead.';

  @override
  String get assigneeApiLimit =>
      'Current assignees cannot be removed through the available API.';

  @override
  String get assigneeIneligible =>
      'One or more existing assignees are no longer active or eligible. The available API cannot remove them, so assignments cannot be updated.';

  @override
  String get manageAssignees => 'Manage assignees';

  @override
  String get close => 'Close';

  @override
  String get noDepartmentOption => 'No department';

  @override
  String get requestTimedOut =>
      'The request timed out. Check your connection and try again.';

  @override
  String get connectionFailed =>
      'Could not connect to the server. Check your connection and try again.';

  @override
  String get requestFailed => 'The request could not be completed.';

  @override
  String get validationFailed => 'Please check the information you entered.';

  @override
  String get permissionDenied =>
      'You do not have permission to perform this action.';

  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get resourceNotFound => 'The requested item could not be found.';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get serverFailure =>
      'The server encountered an error. Please try again later.';

  @override
  String get validationGeneric => 'Please check the information you entered.';

  @override
  String get userActionDeactivate => 'Deactivate';

  @override
  String get userActionActivate => 'Activate';

  @override
  String get deactivateUser => 'Deactivate user';

  @override
  String get activateUser => 'Activate user';

  @override
  String get deactivateUserConfirm => 'Deactivate user?';

  @override
  String get userDeactivateSelf => 'You cannot deactivate your own account.';

  @override
  String get userDeactivated => 'User deactivated successfully.';

  @override
  String get userActivated => 'User activated successfully.';

  @override
  String get userUpdatedReadError =>
      'The updated user details could not be read.';

  @override
  String get userSavedReadError => 'The saved user could not be read.';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get userId => 'User ID';

  @override
  String get filterByRole => 'Filter by role';

  @override
  String get filterByStatus => 'Filter by status';

  @override
  String get noUsersYet => 'No users yet';

  @override
  String get createUserPrompt => 'Create a user to get started.';

  @override
  String get allAccountStatuses => 'All account statuses';

  @override
  String get selectRole => 'Select a role.';

  @override
  String get selectSupportedRole => 'Select a supported role.';

  @override
  String get departmentNotFound => 'Department not found.';

  @override
  String get departmentNoAccess =>
      'You do not have permission to view this department.';

  @override
  String get userNoAccess => 'You do not have permission to view this user.';

  @override
  String get myWorkspace => 'My workspace';

  @override
  String get notAvailableYet => 'Not available yet';

  @override
  String get systemOverview => 'System overview';

  @override
  String get totalUsers => 'Total users';

  @override
  String get employeeStatistics => 'Employee statistics';

  @override
  String get filters => 'Filters';

  @override
  String get fromDate => 'From date';

  @override
  String get toDate => 'To date';

  @override
  String get employeeStatsEmpty =>
      'No employee statistics for the selected filters.';

  @override
  String get taskReports => 'Task reports';

  @override
  String get createdBy => 'Created by';

  @override
  String get updateStatus => 'Update status';

  @override
  String usersCount(Object count) {
    return '$count users';
  }

  @override
  String userCount(Object count) {
    return '$count user';
  }

  @override
  String get accountHolderDescription =>
      'Enter the account holder?s identity and sign-in details.';

  @override
  String get updateAccountInfo => 'Update account information';

  @override
  String get addNewAccount => 'Add a new account';

  @override
  String get fullName => 'Full name';

  @override
  String get userNameRequired => 'Enter your name.';

  @override
  String get newPasswordOptional => 'New password (optional)';

  @override
  String get departmentNotRequiredForAdmins =>
      'Department (not required for administrators)';

  @override
  String get emailEnter => 'Enter an email address.';

  @override
  String get passwordEnter => 'Enter a password.';

  @override
  String get passwordLength => 'Password must be between 8 and 128 characters.';

  @override
  String get accountCannotDeactivate => 'Your account cannot be deactivated';

  @override
  String get unnamedUser => 'Unnamed user';

  @override
  String get emailNotProvided => 'No email provided';

  @override
  String get accountStatus => 'Account status';

  @override
  String get usersCouldNotLoad => 'Users could not be loaded.';

  @override
  String get searchNameEmail => 'Search name or email';

  @override
  String get filterByDepartment => 'Filter by department';

  @override
  String get noMatchingUsers => 'No matching users';

  @override
  String get adjustSearchFilters => 'Try adjusting your search or filters.';

  @override
  String get anyDate => 'Any date';

  @override
  String totalTasksMetric(Object count) {
    return 'Total tasks: $count';
  }

  @override
  String statusMetric(Object count, Object status) {
    return '$status: $count';
  }

  @override
  String overdueTasksMetric(Object count) {
    return 'Overdue tasks: $count';
  }

  @override
  String completionRate(Object rate) {
    return 'Completion rate: $rate%';
  }

  @override
  String assignedTasksMetric(Object count) {
    return 'Assigned tasks: $count';
  }

  @override
  String responsibleTasksMetric(Object count) {
    return 'Responsible tasks: $count';
  }

  @override
  String overdueAssignedTasksMetric(Object count) {
    return 'Overdue assigned tasks: $count';
  }

  @override
  String get completionRateLabel => 'Completion rate';

  @override
  String get reportStatusDistribution => 'Status distribution';

  @override
  String get reportPriorityDistribution => 'Priority distribution';

  @override
  String get completionTransitions => 'Recorded completion transitions';

  @override
  String get completionTransitionsDescription =>
      'Based on available task history; this may not represent complete historical performance.';

  @override
  String get departmentStatistics => 'Department statistics';

  @override
  String get currentAssignmentsOnly =>
      'Current assignments only; counts are not productivity or effort measures.';

  @override
  String get snapshotMetricDescription =>
      'Snapshot metrics use task creation dates. Completion trends show recorded status transitions.';

  @override
  String get noCompletionTransitions =>
      'No recorded completion transitions for this period.';

  @override
  String get adminWorkspace => 'Administrator workspace';

  @override
  String get managerWorkspace => 'Department manager workspace';

  @override
  String signedInAs(Object name) {
    return 'Signed in as $name';
  }

  @override
  String get viewTasksAccount => 'View the tasks available to your account.';

  @override
  String chooseDateLabel(Object label) {
    return 'Choose $label';
  }

  @override
  String get accountIdentityDetails =>
      'Enter the account holder\'s identity and sign-in details.';

  @override
  String get chooseRoleDepartment => 'Choose the role and required department.';

  @override
  String get assignedUsers => 'Assigned users';

  @override
  String get refreshComments => 'Refresh comments';

  @override
  String get addComment => 'Add a comment';

  @override
  String get uploadAttachment => 'Upload attachment';

  @override
  String get departmentId => 'Department ID';

  @override
  String get departmentFormIntro =>
      'Add a recognizable name and optional description.';

  @override
  String get departmentName => 'Department name';

  @override
  String get optionalDescription => 'Description (optional)';

  @override
  String get refreshDepartments => 'Refresh departments';

  @override
  String get managementSection => 'Management';

  @override
  String get manageAccountsAccess => 'Manage company accounts and access.';

  @override
  String get manageDepartmentsDescriptions =>
      'Manage company departments and descriptions.';

  @override
  String get taskManagementSection => 'Task Management';

  @override
  String get createTrackWork => 'Create and track work across teams.';

  @override
  String get reviewTaskTrends => 'Review task trends and team statistics.';

  @override
  String get organizationOverview =>
      'Here is an overview of your organization.';

  @override
  String get totalDepartmentsLabel => 'Total departments';

  @override
  String get departmentCountExplanation =>
      'The department total is based on the complete API collection.';

  @override
  String get dashboardStatsUnavailable =>
      'Some dashboard statistics are not available yet.';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get trash => 'Trash';

  @override
  String get trashTasks => 'Deleted Tasks';

  @override
  String get trashTooltip => 'View deleted tasks';

  @override
  String get archive => 'Archive';

  @override
  String get archives => 'Archives';

  @override
  String get archiveTooltip => 'View archived tasks';

  @override
  String get restore => 'Restore';

  @override
  String get restoreTooltip => 'Restore task';

  @override
  String get forceArchive => 'Archive';

  @override
  String get forceArchiveTooltip => 'Permanently archive task';

  @override
  String get archiveConfirm => 'Archive task?';

  @override
  String get archiveConfirmDescription =>
      'This action is irreversible. The task will be permanently moved to the archive.';

  @override
  String get errorRestoreFailed => 'Failed to restore task. Please try again.';

  @override
  String get errorArchiveFailed => 'Failed to archive task. Please try again.';

  @override
  String get errorRestoreActive => 'Only soft-deleted tasks can be restored.';

  @override
  String get errorArchiveActive => 'Only active tasks can be archived.';

  @override
  String get errorNoPermission =>
      'You do not have permission to perform this action.';

  @override
  String get loadingArchives => 'Loading archives…';

  @override
  String get emptyArchives => 'No archives found';

  @override
  String get errorArchives => 'Failed to load archives. Please try again.';

  @override
  String get archiveDetail => 'Archive Details';

  @override
  String get archiveTask => 'Task';

  @override
  String get archiveStatus => 'Status';

  @override
  String get archivePriority => 'Priority';

  @override
  String get archiveCreated => 'Created';

  @override
  String get archiveArchived => 'Archived';

  @override
  String get archiveArchiver => 'Archived by';

  @override
  String get archiveAssignments => 'Assignments';

  @override
  String get archiveAssignmentResponsible => 'Responsible';

  @override
  String get archiveComments => 'Comments';

  @override
  String get archiveComment => 'Comment';

  @override
  String get archiveCommentDeleted => 'Deleted comment';

  @override
  String get archiveAttachments => 'Attachments';

  @override
  String get archiveAttachmentName => 'Name';

  @override
  String get archiveAttachmentType => 'Type';

  @override
  String get archiveAttachmentSize => 'Size';

  @override
  String get archiveAttachmentUploaded => 'Uploaded';

  @override
  String get archiveAttachmentCleanup => 'Cleanup status';

  @override
  String get archiveAttachmentAttempts => 'Attempts';

  @override
  String get archiveAttemptedAt => 'Attempted at';

  @override
  String get archiveCompletedAt => 'Completed at';

  @override
  String get noMoreItems => 'No more items';

  @override
  String get deleteDepartment => 'Delete department';

  @override
  String get deleteDepartmentConfirm =>
      'Are you sure you want to delete this department?';

  @override
  String get departmentDeleted => 'Department deleted successfully.';

  @override
  String get employeesCountLabel => 'Employees';

  @override
  String get tasksCountLabel => 'Tasks';

  @override
  String get removeAssignee => 'Remove assignee';

  @override
  String get removeAssigneeConfirm =>
      'Are you sure you want to remove this assignee?';

  @override
  String get cannotRemoveResponsible =>
      'Cannot remove the only responsible assignee. Assign another responsible user first.';

  @override
  String get assigneeRemoved => 'Assignee removed.';

  @override
  String get completedAt => 'Completed at';

  @override
  String get recentActivities => 'Recent Activities';

  @override
  String get recentActivitiesEmpty => 'No recent activities';

  @override
  String get activityCreated => 'Created task';

  @override
  String get activityUpdated => 'Updated task';

  @override
  String get activityStatusChanged => 'Changed status';

  @override
  String get activityDueDateChanged => 'Changed due date';

  @override
  String get activityPriorityChanged => 'Changed priority';

  @override
  String get activityDeleted => 'Deleted task';

  @override
  String get activityRestored => 'Restored task';

  @override
  String get activityUnknown => 'Activity';

  @override
  String get activityBy => 'by';

  @override
  String get activityOnTask => 'on task';

  @override
  String get recentActivitiesFailed => 'Failed to load recent activities';

  @override
  String get retryActivities => 'Retry activities';

  @override
  String get remove => 'Remove';

  @override
  String get upcomingTasks => 'Upcoming tasks';

  @override
  String get upcomingTasksDescription => 'Tasks due in the next 3 days';

  @override
  String get noUpcomingTasks => 'No upcoming tasks';

  @override
  String get upcomingTasksEmptyDescription =>
      'Tasks assigned to you with due dates in the next three days will appear here.';

  @override
  String get assignedToLabel => 'Assigned to';

  @override
  String get notOverdueTasks => 'Not overdue';

  @override
  String get sortByLabel => 'Sort by';

  @override
  String get noSorting => 'No sorting';

  @override
  String get sortCreatedAt => 'Created at';

  @override
  String get sortDueDate => 'Due date';

  @override
  String get sortPriority => 'Priority';

  @override
  String get sortStatus => 'Status';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortDirectionLabel => 'Direction';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email address and we will send you a reset link.';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordTitle => 'Enter new password';

  @override
  String get resetPasswordSubtitle =>
      'Enter your email, reset token, and new password below.';

  @override
  String get resetLinkSent =>
      'If an account exists for this email, a password reset link has been sent.';

  @override
  String get resetAnother => 'Send another link';

  @override
  String get sendResetLinkButton => 'Send reset link';

  @override
  String get resetToken => 'Reset token';

  @override
  String get resetTokenHint => 'Enter the token from the reset email';

  @override
  String get resetTokenRequired => 'Please enter the reset token.';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get resetPasswordButton => 'Reset password';

  @override
  String get passwordResetSuccess =>
      'Your password has been reset successfully. Please sign in with your new password.';
}
