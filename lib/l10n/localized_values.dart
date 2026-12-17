import '../features/auth/models/auth_user.dart';
import '../features/reports/models/reports_filters.dart';
import '../features/tasks/models/task.dart';
import '../features/users/models/managed_user.dart';
import 'app_localizations.dart';

extension LocalizedValues on AppLocalizations {
  String taskStatus(TaskStatus status) => switch (status) {
    TaskStatus.pending => pending,
    TaskStatus.inProgress => inProgress,
    TaskStatus.onHold => onHold,
    TaskStatus.completed => completed,
    TaskStatus.cancelled => cancelled,
  };

  String taskPriority(TaskPriority priority) => switch (priority) {
    TaskPriority.low => low,
    TaskPriority.medium => medium,
    TaskPriority.high => high,
    TaskPriority.urgent => urgent,
  };

  String appRole(AppRole role) => switch (role) {
    AppRole.admin => admin,
    AppRole.departmentManager => departmentManager,
    AppRole.employee => employee,
  };

  String roleApiName(String roleName) => switch (roleName) {
    'admin' => admin,
    'department_manager' => departmentManager,
    'employee' => employee,
    _ => roleName,
  };

  String userStatus(UserStatus status) => switch (status) {
    UserStatus.active => active,
    UserStatus.inactive => inactive,
  };

  String reportInterval(ReportInterval interval) => switch (interval) {
    ReportInterval.day => day,
    ReportInterval.week => week,
    ReportInterval.month => month,
  };
}
