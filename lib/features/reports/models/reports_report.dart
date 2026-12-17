import '../../tasks/models/task.dart';
import 'reports_filters.dart';

class ReportsReport {
  const ReportsReport({
    required this.filtersApplied,
    required this.generatedAt,
    required this.overview,
    required this.statusDistribution,
    required this.priorityDistribution,
    required this.completionTrend,
    required this.employeeStatistics,
    this.departmentStatistics,
  });

  final AppliedReportsFilters filtersApplied;
  final DateTime generatedAt;
  final ReportsOverview overview;
  final List<StatusDistribution> statusDistribution;
  final List<PriorityDistribution> priorityDistribution;
  final List<CompletionTrendPoint> completionTrend;
  final List<DepartmentStatistics>? departmentStatistics;
  final List<EmployeeStatistics> employeeStatistics;

  factory ReportsReport.fromResponse(Object? value) {
    final response = _readObject(value, 'reports response');
    final data = _readObject(response['data'], 'reports.data');
    final departments = data['department_statistics'];

    return ReportsReport(
      filtersApplied: AppliedReportsFilters.fromJson(
        _readObject(data['filters_applied'], 'reports.filters_applied'),
      ),
      generatedAt: _readDateTime(data['generated_at'], 'reports.generated_at'),
      overview: ReportsOverview.fromJson(
        _readObject(data['overview'], 'reports.overview'),
      ),
      statusDistribution: _readList(
        data['status_distribution'],
        'reports.status_distribution',
        StatusDistribution.fromJson,
      ),
      priorityDistribution: _readList(
        data['priority_distribution'],
        'reports.priority_distribution',
        PriorityDistribution.fromJson,
      ),
      completionTrend: _readList(
        data['completion_trend'],
        'reports.completion_trend',
        CompletionTrendPoint.fromJson,
      ),
      departmentStatistics: departments == null
          ? null
          : _readList(
              departments,
              'reports.department_statistics',
              DepartmentStatistics.fromJson,
            ),
      employeeStatistics: _readList(
        data['employee_statistics'],
        'reports.employee_statistics',
        EmployeeStatistics.fromJson,
      ),
    );
  }
}

class AppliedReportsFilters {
  const AppliedReportsFilters({
    this.from,
    this.to,
    this.departmentId,
    this.employeeId,
    this.status,
    this.priority,
    required this.interval,
    required this.snapshotRange,
    required this.trendFrom,
    required this.trendTo,
    required this.overdueAsOf,
    required this.timezone,
  });

  final DateTime? from;
  final DateTime? to;
  final int? departmentId;
  final int? employeeId;
  final TaskStatus? status;
  final TaskPriority? priority;
  final ReportInterval interval;
  final String snapshotRange;
  final DateTime trendFrom;
  final DateTime trendTo;
  final DateTime overdueAsOf;
  final String timezone;

  factory AppliedReportsFilters.fromJson(Map<String, dynamic> json) {
    return AppliedReportsFilters(
      from: _readOptionalDate(json['from'], 'filters_applied.from'),
      to: _readOptionalDate(json['to'], 'filters_applied.to'),
      departmentId: _readOptionalInt(
        json['department_id'],
        'filters_applied.department_id',
      ),
      employeeId: _readOptionalInt(
        json['employee_id'],
        'filters_applied.employee_id',
      ),
      status: json['status'] == null ? null : TaskStatus.parse(json['status']),
      priority: json['priority'] == null
          ? null
          : TaskPriority.parse(json['priority']),
      interval: ReportInterval.parse(json['interval']),
      snapshotRange: _readString(
        json['snapshot_range'],
        'filters_applied.snapshot_range',
      ),
      trendFrom: _readDateTime(
        json['trend_from'],
        'filters_applied.trend_from',
      ),
      trendTo: _readDateTime(json['trend_to'], 'filters_applied.trend_to'),
      overdueAsOf: _readDateTime(
        json['overdue_as_of'],
        'filters_applied.overdue_as_of',
      ),
      timezone: _readString(json['timezone'], 'filters_applied.timezone'),
    );
  }
}

class ReportsOverview {
  const ReportsOverview({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.inProgressTasks,
    required this.onHoldTasks,
    required this.cancelledTasks,
    required this.overdueTasks,
  });

  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int inProgressTasks;
  final int onHoldTasks;
  final int cancelledTasks;
  final int overdueTasks;

  factory ReportsOverview.fromJson(Map<String, dynamic> json) {
    return ReportsOverview(
      totalTasks: _readInt(json['total_tasks'], 'overview.total_tasks'),
      completedTasks: _readInt(
        json['completed_tasks'],
        'overview.completed_tasks',
      ),
      pendingTasks: _readInt(json['pending_tasks'], 'overview.pending_tasks'),
      inProgressTasks: _readInt(
        json['in_progress_tasks'],
        'overview.in_progress_tasks',
      ),
      onHoldTasks: _readInt(json['on_hold_tasks'], 'overview.on_hold_tasks'),
      cancelledTasks: _readInt(
        json['cancelled_tasks'],
        'overview.cancelled_tasks',
      ),
      overdueTasks: _readInt(json['overdue_tasks'], 'overview.overdue_tasks'),
    );
  }
}

class StatusDistribution {
  const StatusDistribution({required this.status, required this.count});

  final TaskStatus status;
  final int count;

  factory StatusDistribution.fromJson(Map<String, dynamic> json) {
    return StatusDistribution(
      status: TaskStatus.parse(json['status']),
      count: _readInt(json['count'], 'status_distribution.count'),
    );
  }
}

class PriorityDistribution {
  const PriorityDistribution({required this.priority, required this.count});

  final TaskPriority priority;
  final int count;

  factory PriorityDistribution.fromJson(Map<String, dynamic> json) {
    return PriorityDistribution(
      priority: TaskPriority.parse(json['priority']),
      count: _readInt(json['count'], 'priority_distribution.count'),
    );
  }
}

class CompletionTrendPoint {
  const CompletionTrendPoint({
    required this.period,
    required this.completionCount,
  });

  final String period;
  final int completionCount;

  factory CompletionTrendPoint.fromJson(Map<String, dynamic> json) {
    return CompletionTrendPoint(
      period: _readString(json['period'], 'completion_trend.period'),
      completionCount: _readInt(
        json['completion_count'],
        'completion_trend.completion_count',
      ),
    );
  }
}

class DepartmentStatistics {
  const DepartmentStatistics({
    required this.departmentId,
    required this.departmentName,
    required this.totalTasks,
    required this.statusCounts,
    required this.overdueTasks,
    required this.completionRate,
  });

  final int departmentId;
  final String departmentName;
  final int totalTasks;
  final Map<TaskStatus, int> statusCounts;
  final int overdueTasks;
  final double completionRate;

  factory DepartmentStatistics.fromJson(Map<String, dynamic> json) {
    return DepartmentStatistics(
      departmentId: _readInt(
        json['department_id'],
        'department_statistics.department_id',
      ),
      departmentName: _readString(
        json['department_name'],
        'department_statistics.department_name',
      ),
      totalTasks: _readInt(
        json['total_tasks'],
        'department_statistics.total_tasks',
      ),
      statusCounts: _readStatusCounts(
        json['status_counts'],
        'department_statistics.status_counts',
      ),
      overdueTasks: _readInt(
        json['overdue_tasks'],
        'department_statistics.overdue_tasks',
      ),
      completionRate: _readDouble(
        json['completion_rate'],
        'department_statistics.completion_rate',
      ),
    );
  }
}

class EmployeeStatistics {
  const EmployeeStatistics({
    required this.employeeId,
    required this.employeeName,
    required this.assignedTaskCount,
    required this.statusCounts,
    required this.overdueAssignedTasks,
    required this.responsibleTaskCount,
  });

  final int employeeId;
  final String employeeName;
  final int assignedTaskCount;
  final Map<TaskStatus, int> statusCounts;
  final int overdueAssignedTasks;
  final int responsibleTaskCount;

  factory EmployeeStatistics.fromJson(Map<String, dynamic> json) {
    return EmployeeStatistics(
      employeeId: _readInt(
        json['employee_id'],
        'employee_statistics.employee_id',
      ),
      employeeName: _readString(
        json['employee_name'],
        'employee_statistics.employee_name',
      ),
      assignedTaskCount: _readInt(
        json['assigned_task_count'],
        'employee_statistics.assigned_task_count',
      ),
      statusCounts: _readStatusCounts(
        json['status_counts'],
        'employee_statistics.status_counts',
      ),
      overdueAssignedTasks: _readInt(
        json['overdue_assigned_tasks'],
        'employee_statistics.overdue_assigned_tasks',
      ),
      responsibleTaskCount: _readInt(
        json['responsible_task_count'],
        'employee_statistics.responsible_task_count',
      ),
    );
  }
}

Map<TaskStatus, int> _readStatusCounts(Object? value, String field) {
  final json = value == null ? <String, dynamic>{} : _readObject(value, field);
  final counts = {for (final status in TaskStatus.values) status: 0};
  for (final entry in json.entries) {
    final status = TaskStatus.parse(entry.key);
    counts[status] = _readInt(entry.value, '$field.${entry.key}');
  }
  return Map.unmodifiable(counts);
}

List<T> _readList<T>(
  Object? value,
  String field,
  T Function(Map<String, dynamic>) parse,
) {
  if (value == null) {
    return const [];
  }
  if (value is! List) {
    throw FormatException('The response contains an invalid $field list.');
  }
  return value
      .map((item) => parse(_readObject(item, '$field item')))
      .toList(growable: false);
}

Map<String, dynamic> _readObject(Object? value, String field) {
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  throw FormatException('The response contains an invalid $field object.');
}

int _readInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('The response contains an invalid $field count.');
}

int? _readOptionalInt(Object? value, String field) {
  return value == null ? null : _readInt(value, field);
}

double _readDouble(Object? value, String field) {
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('The response contains an invalid $field value.');
}

String _readString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('The response contains an invalid $field value.');
}

DateTime _readDateTime(Object? value, String field) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  throw FormatException('The response contains an invalid $field date.');
}

DateTime? _readOptionalDate(Object? value, String field) {
  return value == null ? null : _readDateTime(value, field);
}
