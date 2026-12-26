import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Management System'**
  String get appTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @myTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get myTasks;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @departmentManagement.
  ///
  /// In en, this message translates to:
  /// **'Department Management'**
  String get departmentManagement;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unknownError;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @onHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get onHold;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get admin;

  /// No description provided for @departmentManager.
  ///
  /// In en, this message translates to:
  /// **'Department manager'**
  String get departmentManager;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {count} days'**
  String dueInDays(Object count);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(Object date);

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String createdOn(Object date);

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeUser(Object name);

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get selectLanguage;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageChanged;

  /// No description provided for @sessionLoading.
  ///
  /// In en, this message translates to:
  /// **'Restoring your session…'**
  String get sessionLoading;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get noTasks;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get noNotifications;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @allPriorities.
  ///
  /// In en, this message translates to:
  /// **'All priorities'**
  String get allPriorities;

  /// No description provided for @allDepartments.
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get allDepartments;

  /// No description provided for @allEmployees.
  ///
  /// In en, this message translates to:
  /// **'All employees'**
  String get allEmployees;

  /// No description provided for @allRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get allRoles;

  /// No description provided for @allStatusesUsers.
  ///
  /// In en, this message translates to:
  /// **'All account statuses'**
  String get allStatusesUsers;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// No description provided for @statusFilter.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusFilter(Object status);

  /// No description provided for @priorityFilter.
  ///
  /// In en, this message translates to:
  /// **'Priority: {priority}'**
  String priorityFilter(Object priority);

  /// No description provided for @prioritySuffix.
  ///
  /// In en, this message translates to:
  /// **'{priority} priority'**
  String prioritySuffix(Object priority);

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @noDepartment.
  ///
  /// In en, this message translates to:
  /// **'No department'**
  String get noDepartment;

  /// No description provided for @departmentNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Department not assigned'**
  String get departmentNotAssigned;

  /// No description provided for @responsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get responsible;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'User {id}'**
  String unknownUser(Object id);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get createTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTask;

  /// No description provided for @createUser.
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get createUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @createDepartment.
  ///
  /// In en, this message translates to:
  /// **'Create department'**
  String get createDepartment;

  /// No description provided for @editDepartment.
  ///
  /// In en, this message translates to:
  /// **'Edit department'**
  String get editDepartment;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskTitle;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks by title'**
  String get searchTasks;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get searchUsers;

  /// No description provided for @createTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get createTaskTooltip;

  /// No description provided for @refreshTasks.
  ///
  /// In en, this message translates to:
  /// **'Refresh tasks'**
  String get refreshTasks;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @overdueTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String overdueTasks(Object count);

  /// No description provided for @viewAllTasks.
  ///
  /// In en, this message translates to:
  /// **'View all tasks'**
  String get viewAllTasks;

  /// No description provided for @totalTasks.
  ///
  /// In en, this message translates to:
  /// **'Total tasks'**
  String get totalTasks;

  /// No description provided for @departmentTasks.
  ///
  /// In en, this message translates to:
  /// **'Department tasks'**
  String get departmentTasks;

  /// No description provided for @overdueLabel.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueLabel;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingLabel;

  /// No description provided for @inProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgressLabel;

  /// No description provided for @openTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get openTasks;

  /// No description provided for @reportsAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analytics'**
  String get reportsAnalytics;

  /// No description provided for @departmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Department details'**
  String get departmentDetails;

  /// No description provided for @userDetails.
  ///
  /// In en, this message translates to:
  /// **'User details'**
  String get userDetails;

  /// No description provided for @taskDetails.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetails;

  /// No description provided for @departmentCreated.
  ///
  /// In en, this message translates to:
  /// **'Department created successfully.'**
  String get departmentCreated;

  /// No description provided for @departmentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Department updated successfully.'**
  String get departmentUpdated;

  /// No description provided for @userCreated.
  ///
  /// In en, this message translates to:
  /// **'User created successfully.'**
  String get userCreated;

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'User updated successfully.'**
  String get userUpdated;

  /// No description provided for @commentAdded.
  ///
  /// In en, this message translates to:
  /// **'Comment added.'**
  String get commentAdded;

  /// No description provided for @attachmentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Attachment uploaded.'**
  String get attachmentUploaded;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get deleteTaskConfirm;

  /// No description provided for @deleteTaskDescription.
  ///
  /// In en, this message translates to:
  /// **'This task will be permanently deleted.'**
  String get deleteTaskDescription;

  /// No description provided for @noTaskFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found.'**
  String get noTaskFound;

  /// No description provided for @noUserFound.
  ///
  /// In en, this message translates to:
  /// **'User not found.'**
  String get noUserFound;

  /// No description provided for @noDepartmentFound.
  ///
  /// In en, this message translates to:
  /// **'Department not found.'**
  String get noDepartmentFound;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get noComments;

  /// No description provided for @noAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments yet.'**
  String get noAttachments;

  /// No description provided for @noTaskHistory.
  ///
  /// In en, this message translates to:
  /// **'No task history is available.'**
  String get noTaskHistory;

  /// No description provided for @noAssignments.
  ///
  /// In en, this message translates to:
  /// **'No users are assigned yet.'**
  String get noAssignments;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @postComment.
  ///
  /// In en, this message translates to:
  /// **'Post comment'**
  String get postComment;

  /// No description provided for @editComment.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editComment;

  /// No description provided for @editCommentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editCommentTooltip;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @deleteCommentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteCommentTooltip;

  /// No description provided for @deleteCommentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this comment?'**
  String get deleteCommentConfirm;

  /// No description provided for @commentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Comment updated.'**
  String get commentUpdated;

  /// No description provided for @commentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted.'**
  String get commentDeleted;

  /// No description provided for @enterComment.
  ///
  /// In en, this message translates to:
  /// **'Enter a comment.'**
  String get enterComment;

  /// No description provided for @commentText.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentText;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @createAssignment.
  ///
  /// In en, this message translates to:
  /// **'Save assignments'**
  String get createAssignment;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @signOutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutTooltip;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose {label}'**
  String chooseDate(Object label);

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear {label}'**
  String clearDate(Object label);

  /// No description provided for @selectDepartment.
  ///
  /// In en, this message translates to:
  /// **'Select a department'**
  String get selectDepartment;

  /// No description provided for @departmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get departmentLabel;

  /// No description provided for @employeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employeeLabel;

  /// No description provided for @trendInterval.
  ///
  /// In en, this message translates to:
  /// **'Trend interval'**
  String get trendInterval;

  /// No description provided for @searchDepartments.
  ///
  /// In en, this message translates to:
  /// **'Search departments by name'**
  String get searchDepartments;

  /// No description provided for @permissionTaskManage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to manage tasks.'**
  String get permissionTaskManage;

  /// No description provided for @permissionUserManage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to manage users.'**
  String get permissionUserManage;

  /// No description provided for @permissionDepartmentManage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to manage departments.'**
  String get permissionDepartmentManage;

  /// No description provided for @permissionDepartmentView.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this department.'**
  String get permissionDepartmentView;

  /// No description provided for @permissionUserView.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this user.'**
  String get permissionUserView;

  /// No description provided for @noActiveEmployees.
  ///
  /// In en, this message translates to:
  /// **'No active employees are available to assign.'**
  String get noActiveEmployees;

  /// No description provided for @searchTaskEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your filters.'**
  String get searchTaskEmpty;

  /// No description provided for @loadingTasks.
  ///
  /// In en, this message translates to:
  /// **'Loading tasks…'**
  String get loadingTasks;

  /// No description provided for @loadingUsers.
  ///
  /// In en, this message translates to:
  /// **'Loading users…'**
  String get loadingUsers;

  /// No description provided for @loadingDepartments.
  ///
  /// In en, this message translates to:
  /// **'Loading departments…'**
  String get loadingDepartments;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get loginTitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @noDepartmentsConfigured.
  ///
  /// In en, this message translates to:
  /// **'No departments are configured yet.'**
  String get noDepartmentsConfigured;

  /// No description provided for @loadingDepartmentSummary.
  ///
  /// In en, this message translates to:
  /// **'Loading department summary...'**
  String get loadingDepartmentSummary;

  /// No description provided for @reportsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reports are unavailable right now.'**
  String get reportsUnavailable;

  /// No description provided for @emptyNotifications.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get emptyNotifications;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Unread notifications'**
  String get unreadNotifications;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markRead;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @allRolesLabel.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get allRolesLabel;

  /// No description provided for @allStatusesLabel.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatusesLabel;

  /// No description provided for @departmentSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search departments'**
  String get departmentSearchHint;

  /// No description provided for @userSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get userSearchHint;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @taskInformation.
  ///
  /// In en, this message translates to:
  /// **'Task information'**
  String get taskInformation;

  /// No description provided for @schedulingDepartment.
  ///
  /// In en, this message translates to:
  /// **'Scheduling and department'**
  String get schedulingDepartment;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetails;

  /// No description provided for @accessDepartment.
  ///
  /// In en, this message translates to:
  /// **'Access and department'**
  String get accessDepartment;

  /// No description provided for @departmentInformation.
  ///
  /// In en, this message translates to:
  /// **'Department information'**
  String get departmentInformation;

  /// No description provided for @activeEmployeesTip.
  ///
  /// In en, this message translates to:
  /// **'Select one or more employees, then choose one responsible lead'**
  String get activeEmployeesTip;

  /// No description provided for @assigneeRemovalNote.
  ///
  /// In en, this message translates to:
  /// **'Existing assignees cannot be removed here.'**
  String get assigneeRemovalNote;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotificationsYet;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedAt(Object date);

  /// No description provided for @departmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} departments'**
  String departmentCount(Object count);

  /// No description provided for @employeeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} employees'**
  String employeeCount(Object count);

  /// No description provided for @taskCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tasks'**
  String taskCount(Object count);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your organization account to continue.'**
  String get loginSubtitle;

  /// No description provided for @organizationAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Your access and workspace are managed by your organization.'**
  String get organizationAccessNote;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @brandSlogan.
  ///
  /// In en, this message translates to:
  /// **'Plan clearly. Work together.'**
  String get brandSlogan;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @creatorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Creator unavailable'**
  String get creatorUnavailable;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get addTask;

  /// No description provided for @updateTaskInfo.
  ///
  /// In en, this message translates to:
  /// **'Update task information'**
  String get updateTaskInfo;

  /// No description provided for @sectionTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a clear title and description.'**
  String get sectionTaskSubtitle;

  /// No description provided for @sectionScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set priority, due date, and department.'**
  String get sectionScheduleSubtitle;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @chooseDueDate.
  ///
  /// In en, this message translates to:
  /// **'Choose due date'**
  String get chooseDueDate;

  /// No description provided for @clearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get clearDueDate;

  /// No description provided for @yourDepartmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your department is unavailable.'**
  String get yourDepartmentUnavailable;

  /// No description provided for @enterTaskField.
  ///
  /// In en, this message translates to:
  /// **'Enter a task {field}.'**
  String enterTaskField(Object field);

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Task title must be 255 characters or fewer.'**
  String get titleTooLong;

  /// No description provided for @selectDepartmentError.
  ///
  /// In en, this message translates to:
  /// **'Select a department.'**
  String get selectDepartmentError;

  /// No description provided for @companyOverview.
  ///
  /// In en, this message translates to:
  /// **'Company-wide overview'**
  String get companyOverview;

  /// No description provided for @departmentTaskStatus.
  ///
  /// In en, this message translates to:
  /// **'Department task status'**
  String get departmentTaskStatus;

  /// No description provided for @departmentTaskPriority.
  ///
  /// In en, this message translates to:
  /// **'Department task priority'**
  String get departmentTaskPriority;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @companyTaskTotals.
  ///
  /// In en, this message translates to:
  /// **'Task totals and completion across the company'**
  String get companyTaskTotals;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @manageUsers.
  ///
  /// In en, this message translates to:
  /// **'Manage users'**
  String get manageUsers;

  /// No description provided for @manageDepartments.
  ///
  /// In en, this message translates to:
  /// **'Manage departments'**
  String get manageDepartments;

  /// No description provided for @departmentTasksAction.
  ///
  /// In en, this message translates to:
  /// **'Department tasks'**
  String get departmentTasksAction;

  /// No description provided for @teamAssignments.
  ///
  /// In en, this message translates to:
  /// **'Team assignments'**
  String get teamAssignments;

  /// No description provided for @teamAssignmentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Current assigned tasks and responsible counts. These are assignment totals, not productivity measures.'**
  String get teamAssignmentsDescription;

  /// No description provided for @myTasksHeader.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get myTasksHeader;

  /// No description provided for @myTasksDescription.
  ///
  /// In en, this message translates to:
  /// **'A quick look at tasks assigned to you'**
  String get myTasksDescription;

  /// No description provided for @openMyTasks.
  ///
  /// In en, this message translates to:
  /// **'Open my tasks'**
  String get openMyTasks;

  /// No description provided for @tasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksLabel;

  /// No description provided for @completion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completion;

  /// No description provided for @noDepartmentStatistics.
  ///
  /// In en, this message translates to:
  /// **'No department statistics for the selected filters.'**
  String get noDepartmentStatistics;

  /// No description provided for @departmentStatisticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Department totals will appear when report data is available.'**
  String get departmentStatisticsDescription;

  /// No description provided for @noTeamAssignments.
  ///
  /// In en, this message translates to:
  /// **'No team assignments to show'**
  String get noTeamAssignments;

  /// No description provided for @teamAssignmentsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Employee assignment totals will appear when report data is available.'**
  String get teamAssignmentsEmptyDescription;

  /// No description provided for @assignedTasks.
  ///
  /// In en, this message translates to:
  /// **'Assigned tasks'**
  String get assignedTasks;

  /// No description provided for @assignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} assigned'**
  String assignedCount(Object count);

  /// No description provided for @responsibleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} responsible'**
  String responsibleCount(Object count);

  /// No description provided for @pendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String pendingCount(Object count);

  /// No description provided for @inProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in progress'**
  String inProgressCount(Object count);

  /// No description provided for @noAssignedTasks.
  ///
  /// In en, this message translates to:
  /// **'No assigned tasks yet'**
  String get noAssignedTasks;

  /// No description provided for @assignedTasksAppear.
  ///
  /// In en, this message translates to:
  /// **'Tasks assigned to you will appear here.'**
  String get assignedTasksAppear;

  /// No description provided for @dueTodayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Due today · {date}'**
  String dueTodayWithDate(Object date);

  /// No description provided for @dueTomorrowWithDate.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow · {date}'**
  String dueTomorrowWithDate(Object date);

  /// No description provided for @overdueWithDate.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date}'**
  String overdueWithDate(Object date);

  /// No description provided for @dueInDaysWithDate.
  ///
  /// In en, this message translates to:
  /// **'Due in {count} days · {date}'**
  String dueInDaysWithDate(Object count, Object date);

  /// No description provided for @dueDateWithDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDateWithDate(Object date);

  /// No description provided for @viewReports.
  ///
  /// In en, this message translates to:
  /// **'View reports'**
  String get viewReports;

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get assigned;

  /// No description provided for @responsibleCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get responsibleCountLabel;

  /// No description provided for @unavailableData.
  ///
  /// In en, this message translates to:
  /// **'Dashboard data could not be loaded.'**
  String get unavailableData;

  /// No description provided for @loadingOverview.
  ///
  /// In en, this message translates to:
  /// **'Loading your overview…'**
  String get loadingOverview;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCount(Object count);

  /// No description provided for @dateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get dateUnavailable;

  /// No description provided for @newNotificationsAppear.
  ///
  /// In en, this message translates to:
  /// **'New notifications will appear here.'**
  String get newNotificationsAppear;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be loaded.'**
  String get notificationsUnavailable;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @taskCreatedAction.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get taskCreatedAction;

  /// No description provided for @taskUpdatedAction.
  ///
  /// In en, this message translates to:
  /// **'Task updated'**
  String get taskUpdatedAction;

  /// No description provided for @statusChangedAction.
  ///
  /// In en, this message translates to:
  /// **'Status changed'**
  String get statusChangedAction;

  /// No description provided for @taskAssignedAction.
  ///
  /// In en, this message translates to:
  /// **'Task assigned'**
  String get taskAssignedAction;

  /// No description provided for @commentAddedAction.
  ///
  /// In en, this message translates to:
  /// **'Comment added'**
  String get commentAddedAction;

  /// No description provided for @attachmentAddedAction.
  ///
  /// In en, this message translates to:
  /// **'Attachment added'**
  String get attachmentAddedAction;

  /// No description provided for @assigneeScopeAnyDepartment.
  ///
  /// In en, this message translates to:
  /// **'Choose active employees from any department.'**
  String get assigneeScopeAnyDepartment;

  /// No description provided for @assigneeScopeDepartment.
  ///
  /// In en, this message translates to:
  /// **'Choose active employees in your department.'**
  String get assigneeScopeDepartment;

  /// No description provided for @assignmentTip.
  ///
  /// In en, this message translates to:
  /// **'Select one or more employees, then choose one responsible lead.'**
  String get assignmentTip;

  /// No description provided for @assigneeApiLimit.
  ///
  /// In en, this message translates to:
  /// **'Current assignees cannot be removed through the available API.'**
  String get assigneeApiLimit;

  /// No description provided for @assigneeIneligible.
  ///
  /// In en, this message translates to:
  /// **'One or more existing assignees are no longer active or eligible. The available API cannot remove them, so assignments cannot be updated.'**
  String get assigneeIneligible;

  /// No description provided for @manageAssignees.
  ///
  /// In en, this message translates to:
  /// **'Manage assignees'**
  String get manageAssignees;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @noDepartmentOption.
  ///
  /// In en, this message translates to:
  /// **'No department'**
  String get noDepartmentOption;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and try again.'**
  String get requestTimedOut;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Check your connection and try again.'**
  String get connectionFailed;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed.'**
  String get requestFailed;

  /// No description provided for @validationFailed.
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered.'**
  String get validationFailed;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get permissionDenied;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @resourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item could not be found.'**
  String get resourceNotFound;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get tooManyAttempts;

  /// No description provided for @serverFailure.
  ///
  /// In en, this message translates to:
  /// **'The server encountered an error. Please try again later.'**
  String get serverFailure;

  /// No description provided for @validationGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered.'**
  String get validationGeneric;

  /// No description provided for @userActionDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get userActionDeactivate;

  /// No description provided for @userActionActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get userActionActivate;

  /// No description provided for @deactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Deactivate user'**
  String get deactivateUser;

  /// No description provided for @activateUser.
  ///
  /// In en, this message translates to:
  /// **'Activate user'**
  String get activateUser;

  /// No description provided for @deactivateUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Deactivate user?'**
  String get deactivateUserConfirm;

  /// No description provided for @userDeactivateSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot deactivate your own account.'**
  String get userDeactivateSelf;

  /// No description provided for @userDeactivated.
  ///
  /// In en, this message translates to:
  /// **'User deactivated successfully.'**
  String get userDeactivated;

  /// No description provided for @userActivated.
  ///
  /// In en, this message translates to:
  /// **'User activated successfully.'**
  String get userActivated;

  /// No description provided for @userUpdatedReadError.
  ///
  /// In en, this message translates to:
  /// **'The updated user details could not be read.'**
  String get userUpdatedReadError;

  /// No description provided for @userSavedReadError.
  ///
  /// In en, this message translates to:
  /// **'The saved user could not be read.'**
  String get userSavedReadError;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @filterByRole.
  ///
  /// In en, this message translates to:
  /// **'Filter by role'**
  String get filterByRole;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get filterByStatus;

  /// No description provided for @noUsersYet.
  ///
  /// In en, this message translates to:
  /// **'No users yet'**
  String get noUsersYet;

  /// No description provided for @createUserPrompt.
  ///
  /// In en, this message translates to:
  /// **'Create a user to get started.'**
  String get createUserPrompt;

  /// No description provided for @allAccountStatuses.
  ///
  /// In en, this message translates to:
  /// **'All account statuses'**
  String get allAccountStatuses;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select a role.'**
  String get selectRole;

  /// No description provided for @selectSupportedRole.
  ///
  /// In en, this message translates to:
  /// **'Select a supported role.'**
  String get selectSupportedRole;

  /// No description provided for @departmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Department not found.'**
  String get departmentNotFound;

  /// No description provided for @departmentNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this department.'**
  String get departmentNoAccess;

  /// No description provided for @userNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this user.'**
  String get userNoAccess;

  /// No description provided for @myWorkspace.
  ///
  /// In en, this message translates to:
  /// **'My workspace'**
  String get myWorkspace;

  /// No description provided for @notAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get notAvailableYet;

  /// No description provided for @systemOverview.
  ///
  /// In en, this message translates to:
  /// **'System overview'**
  String get systemOverview;

  /// No description provided for @totalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total users'**
  String get totalUsers;

  /// No description provided for @employeeStatistics.
  ///
  /// In en, this message translates to:
  /// **'Employee statistics'**
  String get employeeStatistics;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get toDate;

  /// No description provided for @employeeStatsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No employee statistics for the selected filters.'**
  String get employeeStatsEmpty;

  /// No description provided for @taskReports.
  ///
  /// In en, this message translates to:
  /// **'Task reports'**
  String get taskReports;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get createdBy;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get updateStatus;

  /// No description provided for @usersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} users'**
  String usersCount(Object count);

  /// No description provided for @userCount.
  ///
  /// In en, this message translates to:
  /// **'{count} user'**
  String userCount(Object count);

  /// No description provided for @accountHolderDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the account holder?s identity and sign-in details.'**
  String get accountHolderDescription;

  /// No description provided for @updateAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Update account information'**
  String get updateAccountInfo;

  /// No description provided for @addNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Add a new account'**
  String get addNewAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @userNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get userNameRequired;

  /// No description provided for @newPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'New password (optional)'**
  String get newPasswordOptional;

  /// No description provided for @departmentNotRequiredForAdmins.
  ///
  /// In en, this message translates to:
  /// **'Department (not required for administrators)'**
  String get departmentNotRequiredForAdmins;

  /// No description provided for @emailEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address.'**
  String get emailEnter;

  /// No description provided for @passwordEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter a password.'**
  String get passwordEnter;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be between 8 and 128 characters.'**
  String get passwordLength;

  /// No description provided for @accountCannotDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot be deactivated'**
  String get accountCannotDeactivate;

  /// No description provided for @unnamedUser.
  ///
  /// In en, this message translates to:
  /// **'Unnamed user'**
  String get unnamedUser;

  /// No description provided for @emailNotProvided.
  ///
  /// In en, this message translates to:
  /// **'No email provided'**
  String get emailNotProvided;

  /// No description provided for @accountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get accountStatus;

  /// No description provided for @usersCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Users could not be loaded.'**
  String get usersCouldNotLoad;

  /// No description provided for @searchNameEmail.
  ///
  /// In en, this message translates to:
  /// **'Search name or email'**
  String get searchNameEmail;

  /// No description provided for @filterByDepartment.
  ///
  /// In en, this message translates to:
  /// **'Filter by department'**
  String get filterByDepartment;

  /// No description provided for @noMatchingUsers.
  ///
  /// In en, this message translates to:
  /// **'No matching users'**
  String get noMatchingUsers;

  /// No description provided for @adjustSearchFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filters.'**
  String get adjustSearchFilters;

  /// No description provided for @anyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get anyDate;

  /// No description provided for @totalTasksMetric.
  ///
  /// In en, this message translates to:
  /// **'Total tasks: {count}'**
  String totalTasksMetric(Object count);

  /// No description provided for @statusMetric.
  ///
  /// In en, this message translates to:
  /// **'{status}: {count}'**
  String statusMetric(Object count, Object status);

  /// No description provided for @overdueTasksMetric.
  ///
  /// In en, this message translates to:
  /// **'Overdue tasks: {count}'**
  String overdueTasksMetric(Object count);

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate: {rate}%'**
  String completionRate(Object rate);

  /// No description provided for @assignedTasksMetric.
  ///
  /// In en, this message translates to:
  /// **'Assigned tasks: {count}'**
  String assignedTasksMetric(Object count);

  /// No description provided for @responsibleTasksMetric.
  ///
  /// In en, this message translates to:
  /// **'Responsible tasks: {count}'**
  String responsibleTasksMetric(Object count);

  /// No description provided for @overdueAssignedTasksMetric.
  ///
  /// In en, this message translates to:
  /// **'Overdue assigned tasks: {count}'**
  String overdueAssignedTasksMetric(Object count);

  /// No description provided for @completionRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRateLabel;

  /// No description provided for @reportStatusDistribution.
  ///
  /// In en, this message translates to:
  /// **'Status distribution'**
  String get reportStatusDistribution;

  /// No description provided for @reportPriorityDistribution.
  ///
  /// In en, this message translates to:
  /// **'Priority distribution'**
  String get reportPriorityDistribution;

  /// No description provided for @completionTransitions.
  ///
  /// In en, this message translates to:
  /// **'Recorded completion transitions'**
  String get completionTransitions;

  /// No description provided for @completionTransitionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Based on available task history; this may not represent complete historical performance.'**
  String get completionTransitionsDescription;

  /// No description provided for @departmentStatistics.
  ///
  /// In en, this message translates to:
  /// **'Department statistics'**
  String get departmentStatistics;

  /// No description provided for @currentAssignmentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Current assignments only; counts are not productivity or effort measures.'**
  String get currentAssignmentsOnly;

  /// No description provided for @snapshotMetricDescription.
  ///
  /// In en, this message translates to:
  /// **'Snapshot metrics use task creation dates. Completion trends show recorded status transitions.'**
  String get snapshotMetricDescription;

  /// No description provided for @noCompletionTransitions.
  ///
  /// In en, this message translates to:
  /// **'No recorded completion transitions for this period.'**
  String get noCompletionTransitions;

  /// No description provided for @adminWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Administrator workspace'**
  String get adminWorkspace;

  /// No description provided for @managerWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Department manager workspace'**
  String get managerWorkspace;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(Object name);

  /// No description provided for @viewTasksAccount.
  ///
  /// In en, this message translates to:
  /// **'View the tasks available to your account.'**
  String get viewTasksAccount;

  /// No description provided for @chooseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose {label}'**
  String chooseDateLabel(Object label);

  /// No description provided for @accountIdentityDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter the account holder\'s identity and sign-in details.'**
  String get accountIdentityDetails;

  /// No description provided for @chooseRoleDepartment.
  ///
  /// In en, this message translates to:
  /// **'Choose the role and required department.'**
  String get chooseRoleDepartment;

  /// No description provided for @assignedUsers.
  ///
  /// In en, this message translates to:
  /// **'Assigned users'**
  String get assignedUsers;

  /// No description provided for @refreshComments.
  ///
  /// In en, this message translates to:
  /// **'Refresh comments'**
  String get refreshComments;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get addComment;

  /// No description provided for @uploadAttachment.
  ///
  /// In en, this message translates to:
  /// **'Upload attachment'**
  String get uploadAttachment;

  /// No description provided for @departmentId.
  ///
  /// In en, this message translates to:
  /// **'Department ID'**
  String get departmentId;

  /// No description provided for @departmentFormIntro.
  ///
  /// In en, this message translates to:
  /// **'Add a recognizable name and optional description.'**
  String get departmentFormIntro;

  /// No description provided for @departmentName.
  ///
  /// In en, this message translates to:
  /// **'Department name'**
  String get departmentName;

  /// No description provided for @optionalDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get optionalDescription;

  /// No description provided for @refreshDepartments.
  ///
  /// In en, this message translates to:
  /// **'Refresh departments'**
  String get refreshDepartments;

  /// No description provided for @managementSection.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get managementSection;

  /// No description provided for @manageAccountsAccess.
  ///
  /// In en, this message translates to:
  /// **'Manage company accounts and access.'**
  String get manageAccountsAccess;

  /// No description provided for @manageDepartmentsDescriptions.
  ///
  /// In en, this message translates to:
  /// **'Manage company departments and descriptions.'**
  String get manageDepartmentsDescriptions;

  /// No description provided for @taskManagementSection.
  ///
  /// In en, this message translates to:
  /// **'Task Management'**
  String get taskManagementSection;

  /// No description provided for @createTrackWork.
  ///
  /// In en, this message translates to:
  /// **'Create and track work across teams.'**
  String get createTrackWork;

  /// No description provided for @reviewTaskTrends.
  ///
  /// In en, this message translates to:
  /// **'Review task trends and team statistics.'**
  String get reviewTaskTrends;

  /// No description provided for @organizationOverview.
  ///
  /// In en, this message translates to:
  /// **'Here is an overview of your organization.'**
  String get organizationOverview;

  /// No description provided for @totalDepartmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total departments'**
  String get totalDepartmentsLabel;

  /// No description provided for @departmentCountExplanation.
  ///
  /// In en, this message translates to:
  /// **'The department total is based on the complete API collection.'**
  String get departmentCountExplanation;

  /// No description provided for @dashboardStatsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some dashboard statistics are not available yet.'**
  String get dashboardStatsUnavailable;

  /// No description provided for @comingSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonLabel;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @trashTasks.
  ///
  /// In en, this message translates to:
  /// **'Deleted Tasks'**
  String get trashTasks;

  /// No description provided for @trashTooltip.
  ///
  /// In en, this message translates to:
  /// **'View deleted tasks'**
  String get trashTooltip;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archives.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get archives;

  /// No description provided for @archiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'View archived tasks'**
  String get archiveTooltip;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'Restore task'**
  String get restoreTooltip;

  /// No description provided for @forceArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get forceArchive;

  /// No description provided for @forceArchiveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Permanently archive task'**
  String get forceArchiveTooltip;

  /// No description provided for @archiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive task?'**
  String get archiveConfirm;

  /// No description provided for @archiveConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'This action is irreversible. The task will be permanently moved to the archive.'**
  String get archiveConfirmDescription;

  /// No description provided for @errorRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore task. Please try again.'**
  String get errorRestoreFailed;

  /// No description provided for @errorArchiveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to archive task. Please try again.'**
  String get errorArchiveFailed;

  /// No description provided for @errorRestoreActive.
  ///
  /// In en, this message translates to:
  /// **'Only soft-deleted tasks can be restored.'**
  String get errorRestoreActive;

  /// No description provided for @errorArchiveActive.
  ///
  /// In en, this message translates to:
  /// **'Only active tasks can be archived.'**
  String get errorArchiveActive;

  /// No description provided for @errorNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get errorNoPermission;

  /// No description provided for @loadingArchives.
  ///
  /// In en, this message translates to:
  /// **'Loading archives…'**
  String get loadingArchives;

  /// No description provided for @emptyArchives.
  ///
  /// In en, this message translates to:
  /// **'No archives found'**
  String get emptyArchives;

  /// No description provided for @errorArchives.
  ///
  /// In en, this message translates to:
  /// **'Failed to load archives. Please try again.'**
  String get errorArchives;

  /// No description provided for @archiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Archive Details'**
  String get archiveDetail;

  /// No description provided for @archiveTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get archiveTask;

  /// No description provided for @archiveStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get archiveStatus;

  /// No description provided for @archivePriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get archivePriority;

  /// No description provided for @archiveCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get archiveCreated;

  /// No description provided for @archiveArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archiveArchived;

  /// No description provided for @archiveArchiver.
  ///
  /// In en, this message translates to:
  /// **'Archived by'**
  String get archiveArchiver;

  /// No description provided for @archiveAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get archiveAssignments;

  /// No description provided for @archiveAssignmentResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get archiveAssignmentResponsible;

  /// No description provided for @archiveComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get archiveComments;

  /// No description provided for @archiveComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get archiveComment;

  /// No description provided for @archiveCommentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted comment'**
  String get archiveCommentDeleted;

  /// No description provided for @archiveAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get archiveAttachments;

  /// No description provided for @archiveAttachmentName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get archiveAttachmentName;

  /// No description provided for @archiveAttachmentType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get archiveAttachmentType;

  /// No description provided for @archiveAttachmentSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get archiveAttachmentSize;

  /// No description provided for @archiveAttachmentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get archiveAttachmentUploaded;

  /// No description provided for @archiveAttachmentCleanup.
  ///
  /// In en, this message translates to:
  /// **'Cleanup status'**
  String get archiveAttachmentCleanup;

  /// No description provided for @archiveAttachmentAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get archiveAttachmentAttempts;

  /// No description provided for @archiveAttemptedAt.
  ///
  /// In en, this message translates to:
  /// **'Attempted at'**
  String get archiveAttemptedAt;

  /// No description provided for @archiveCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed at'**
  String get archiveCompletedAt;

  /// No description provided for @noMoreItems.
  ///
  /// In en, this message translates to:
  /// **'No more items'**
  String get noMoreItems;

  /// No description provided for @deleteDepartment.
  ///
  /// In en, this message translates to:
  /// **'Delete department'**
  String get deleteDepartment;

  /// No description provided for @deleteDepartmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this department?'**
  String get deleteDepartmentConfirm;

  /// No description provided for @departmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Department deleted successfully.'**
  String get departmentDeleted;

  /// No description provided for @employeesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesCountLabel;

  /// No description provided for @tasksCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksCountLabel;

  /// No description provided for @removeAssignee.
  ///
  /// In en, this message translates to:
  /// **'Remove assignee'**
  String get removeAssignee;

  /// No description provided for @removeAssigneeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this assignee?'**
  String get removeAssigneeConfirm;

  /// No description provided for @cannotRemoveResponsible.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove the only responsible assignee. Assign another responsible user first.'**
  String get cannotRemoveResponsible;

  /// No description provided for @assigneeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Assignee removed.'**
  String get assigneeRemoved;

  /// No description provided for @completedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed at'**
  String get completedAt;

  /// No description provided for @recentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get recentActivities;

  /// No description provided for @recentActivitiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent activities'**
  String get recentActivitiesEmpty;

  /// No description provided for @activityCreated.
  ///
  /// In en, this message translates to:
  /// **'Created task'**
  String get activityCreated;

  /// No description provided for @activityUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated task'**
  String get activityUpdated;

  /// No description provided for @activityStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed status'**
  String get activityStatusChanged;

  /// No description provided for @activityDueDateChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed due date'**
  String get activityDueDateChanged;

  /// No description provided for @activityPriorityChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed priority'**
  String get activityPriorityChanged;

  /// No description provided for @activityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted task'**
  String get activityDeleted;

  /// No description provided for @activityRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored task'**
  String get activityRestored;

  /// No description provided for @activityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityUnknown;

  /// No description provided for @activityBy.
  ///
  /// In en, this message translates to:
  /// **'by'**
  String get activityBy;

  /// No description provided for @activityOnTask.
  ///
  /// In en, this message translates to:
  /// **'on task'**
  String get activityOnTask;

  /// No description provided for @recentActivitiesFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load recent activities'**
  String get recentActivitiesFailed;

  /// No description provided for @retryActivities.
  ///
  /// In en, this message translates to:
  /// **'Retry activities'**
  String get retryActivities;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @upcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming tasks'**
  String get upcomingTasks;

  /// No description provided for @upcomingTasksDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasks due in the next 3 days'**
  String get upcomingTasksDescription;

  /// No description provided for @noUpcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'No upcoming tasks'**
  String get noUpcomingTasks;

  /// No description provided for @upcomingTasksEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasks assigned to you with due dates in the next three days will appear here.'**
  String get upcomingTasksEmptyDescription;

  /// No description provided for @assignedToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedToLabel;

  /// No description provided for @notOverdueTasks.
  ///
  /// In en, this message translates to:
  /// **'Not overdue'**
  String get notOverdueTasks;

  /// No description provided for @sortByLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortByLabel;

  /// No description provided for @noSorting.
  ///
  /// In en, this message translates to:
  /// **'No sorting'**
  String get noSorting;

  /// No description provided for @sortCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created at'**
  String get sortCreatedAt;

  /// No description provided for @sortDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get sortDueDate;

  /// No description provided for @sortPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sortPriority;

  /// No description provided for @sortStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get sortStatus;

  /// No description provided for @sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortTitle;

  /// No description provided for @sortDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get sortDirectionLabel;

  /// No description provided for @ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we will send you a reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email, reset token, and new password below.'**
  String get resetPasswordSubtitle;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a password reset link has been sent.'**
  String get resetLinkSent;

  /// No description provided for @resetAnother.
  ///
  /// In en, this message translates to:
  /// **'Send another link'**
  String get resetAnother;

  /// No description provided for @sendResetLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkButton;

  /// No description provided for @resetToken.
  ///
  /// In en, this message translates to:
  /// **'Reset token'**
  String get resetToken;

  /// No description provided for @resetTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the token from the reset email'**
  String get resetTokenHint;

  /// No description provided for @resetTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the reset token.'**
  String get resetTokenRequired;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordButton;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset successfully. Please sign in with your new password.'**
  String get passwordResetSuccess;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
