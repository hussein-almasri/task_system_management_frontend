import '../../auth/models/auth_user.dart';
import '../../tasks/models/task.dart';

enum ReportInterval {
  day('day', 'Day'),
  week('week', 'Week'),
  month('month', 'Month');

  const ReportInterval(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ReportInterval parse(Object? value) {
    for (final interval in values) {
      if (interval.apiValue == value) {
        return interval;
      }
    }
    throw const FormatException('The reports interval is not supported.');
  }
}

class ReportsFilters {
  const ReportsFilters({
    this.from,
    this.to,
    this.departmentId,
    this.employeeId,
    this.status,
    this.priority,
    this.interval = ReportInterval.day,
  });

  final DateTime? from;
  final DateTime? to;
  final int? departmentId;
  final int? employeeId;
  final TaskStatus? status;
  final TaskPriority? priority;
  final ReportInterval interval;

  factory ReportsFilters.forUser(AuthUser user) {
    return ReportsFilters(
      departmentId: user.role == AppRole.departmentManager
          ? user.department?.id
          : null,
    );
  }

  ReportsFilters copyWith({
    DateTime? from,
    bool clearFrom = false,
    DateTime? to,
    bool clearTo = false,
    int? departmentId,
    bool clearDepartment = false,
    int? employeeId,
    bool clearEmployee = false,
    TaskStatus? status,
    bool clearStatus = false,
    TaskPriority? priority,
    bool clearPriority = false,
    ReportInterval? interval,
  }) {
    return ReportsFilters(
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
      departmentId: clearDepartment ? null : departmentId ?? this.departmentId,
      employeeId: clearEmployee ? null : employeeId ?? this.employeeId,
      status: clearStatus ? null : status ?? this.status,
      priority: clearPriority ? null : priority ?? this.priority,
      interval: interval ?? this.interval,
    );
  }

  Map<String, String> toQueryParameters() {
    return {
      if (from != null) 'from': _formatDate(from!),
      if (to != null) 'to': _formatDate(to!),
      if (departmentId != null) 'department_id': departmentId.toString(),
      if (employeeId != null) 'employee_id': employeeId.toString(),
      if (status != null) 'status': status!.apiValue,
      if (priority != null) 'priority': priority!.apiValue,
      'interval': interval.apiValue,
    };
  }

  bool sameAs(ReportsFilters other) {
    return _sameDate(from, other.from) &&
        _sameDate(to, other.to) &&
        departmentId == other.departmentId &&
        employeeId == other.employeeId &&
        status == other.status &&
        priority == other.priority &&
        interval == other.interval;
  }

  static bool _sameDate(DateTime? first, DateTime? second) {
    if (first == null || second == null) {
      return first == second;
    }
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  static String _formatDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
